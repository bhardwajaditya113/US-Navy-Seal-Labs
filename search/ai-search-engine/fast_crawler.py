"""
Fast Crawler - No AI dependencies
Start crawling immediately to build index
"""
import asyncio
import aiohttp
from bs4 import BeautifulSoup
from urllib.parse import urljoin, urlparse
from database import DatabaseManager, URLQueue, WebPage
from config import Config
from loguru import logger
import hashlib
from datetime import datetime
import re

class FastCrawler:
    """Fast crawler without AI dependencies"""
    
    def __init__(self, max_pages=10000):
        self.db = DatabaseManager(Config.DATABASE_URL)
        self.max_pages = max_pages
        self.pages_crawled = 0
        self.session = None
        
    async def fetch(self, url):
        """Fetch a URL"""
        try:
            timeout = aiohttp.ClientTimeout(total=15, connect=10)
            async with self.session.get(url, timeout=timeout, allow_redirects=True, ssl=False) as response:
                if response.status == 200:
                    content_type = response.headers.get('Content-Type', '')
                    if 'text/html' in content_type:
                        return await response.text()
        except asyncio.CancelledError:
            raise
        except Exception as e:
            logger.debug(f"Failed to fetch {url}: {type(e).__name__}")
        return None
    
    def extract_text(self, html):
        """Extract clean text from HTML"""
        try:
            soup = BeautifulSoup(html, 'html.parser')
            
            # Remove script and style elements
            for script in soup(['script', 'style', 'noscript']):
                script.decompose()
            
            # Get title
            title = soup.title.string if soup.title else ''
            
            # Get meta description
            meta_desc = soup.find('meta', attrs={'name': 'description'})
            description = meta_desc['content'] if meta_desc and 'content' in meta_desc.attrs else ''
            
            # Get text
            text = soup.get_text(separator=' ', strip=True)
            
            # Clean up whitespace
            text = re.sub(r'\s+', ' ', text)
            
            return title, description, text[:100000]  # Limit to 100K chars
        except:
            return '', '', ''
    
    def extract_links(self, html, base_url):
        """Extract links from HTML"""
        try:
            soup = BeautifulSoup(html, 'html.parser')
            links = []
            
            for a in soup.find_all('a', href=True):
                url = urljoin(base_url, a['href'])
                
                # Only http/https
                if url.startswith('http'):
                    links.append(url)
            
            return links
        except:
            return []
    
    async def crawl_url(self, url_item):
        """Crawl a single URL"""
        url = url_item.url
        
        # Fetch
        html = await self.fetch(url)
        if not html:
            # Mark as failed and skip
            session = self.db.get_session()
            try:
                url_item.status = 'failed'
                session.commit()
            finally:
                session.close()
            return []
        
        # Extract content
        title, description, text = self.extract_text(html)
        
        # Save to database
        session = self.db.get_session()
        try:
            url_hash = hashlib.sha256(url.encode()).hexdigest()
            
            # Check if already indexed
            existing = session.query(WebPage).filter_by(url_hash=url_hash).first()
            if existing:
                return []
            
            # Create page
            page = WebPage(
                url=url,
                url_hash=url_hash,
                domain=url_item.domain,
                title=title,
                content=text,
                content_hash=hashlib.sha256(text.encode()).hexdigest(),
                crawled_at=datetime.utcnow()
            )
            session.add(page)
            
            # Update queue status
            url_item.status = 'completed'
            url_item.crawled_at = datetime.utcnow()
            
            session.commit()
            
            self.pages_crawled += 1
            
            if self.pages_crawled % 10 == 0:
                logger.info(f"✓ Crawled {self.pages_crawled}/{self.max_pages} pages")
            
            # Extract new links
            links = self.extract_links(html, url)
            return links
            
        except Exception as e:
            logger.debug(f"Error saving {url}: {e}")
            session.rollback()
            return []
        finally:
            session.close()
    
    async def add_links_to_queue(self, links, depth):
        """Add new links to crawl queue"""
        if not links:
            return
        
        session = self.db.get_session()
        try:
            added = 0
            for url in links[:20]:  # Limit to 20 links per page
                try:
                    parsed = urlparse(url)
                    domain = parsed.netloc
                    
                    url_hash = hashlib.sha256(url.encode()).hexdigest()
                    
                    # Check if already exists
                    existing = session.query(URLQueue).filter_by(url_hash=url_hash).first()
                    if existing:
                        continue
                    
                    # Add to queue
                    queue_item = URLQueue(
                        url=url,
                        url_hash=url_hash,
                        domain=domain,
                        depth=depth + 1,
                        priority=10,
                        status='pending'
                    )
                    session.add(queue_item)
                    added += 1
                except:
                    continue
            
            if added > 0:
                session.commit()
        finally:
            session.close()
    
    async def run(self):
        """Main crawl loop"""
        logger.info("=" * 80)
        logger.info("FAST CRAWLER - Building Search Index")
        logger.info("=" * 80)
        logger.info(f"Target: {self.max_pages:,} pages")
        logger.info(f"Database: {Config.DATABASE_URL}")
        logger.info("=" * 80)
        
        # Create HTTP session
        connector = aiohttp.TCPConnector(limit=50, limit_per_host=2)
        timeout = aiohttp.ClientTimeout(total=30)
        self.session = aiohttp.ClientSession(connector=connector, timeout=timeout)
        
        try:
            while self.pages_crawled < self.max_pages:
                # Get pending URLs
                session = self.db.get_session()
                try:
                    url_items = (session.query(URLQueue)
                               .filter_by(status='pending')
                               .order_by(URLQueue.priority.desc())
                               .limit(50)
                               .all())
                    
                    if not url_items:
                        logger.info("No more URLs to crawl")
                        break
                finally:
                    session.close()
                
                # Crawl URLs
                for url_item in url_items:
                    if self.pages_crawled >= self.max_pages:
                        break
                    
                    links = await self.crawl_url(url_item)
                    await self.add_links_to_queue(links, url_item.depth)
                
                # Small delay
                await asyncio.sleep(0.1)
            
            logger.info("=" * 80)
            logger.info(f"✓ CRAWLING COMPLETE - {self.pages_crawled:,} pages indexed")
            logger.info("=" * 80)
            
        finally:
            await self.session.close()


async def main():
    """Main entry point"""
    import sys
    
    max_pages = 10000
    if len(sys.argv) > 1:
        try:
            max_pages = int(sys.argv[1])
        except:
            pass
    
    crawler = FastCrawler(max_pages=max_pages)
    await crawler.run()
    
    # Show stats
    logger.info("\nFinal Statistics:")
    db = DatabaseManager(Config.DATABASE_URL)
    session = db.get_session()
    try:
        total_pages = session.query(WebPage).count()
        total_urls = session.query(URLQueue).count()
        pending_urls = session.query(URLQueue).filter_by(status='pending').count()
        
        logger.info(f"  Indexed pages: {total_pages:,}")
        logger.info(f"  Total URLs: {total_urls:,}")
        logger.info(f"  Pending URLs: {pending_urls:,}")
        logger.info(f"\n🎉 Your search engine now has {total_pages:,} pages!")
        logger.info("   Open http://localhost:5000 to start searching!")
    finally:
        session.close()


if __name__ == "__main__":
    asyncio.run(main())
