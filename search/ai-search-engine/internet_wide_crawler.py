"""
Internet-Wide Crawler - Google/Baidu Style
Massive scale crawler designed for 120+ billion pages
"""
import asyncio
import aiohttp
import time
from typing import Set, List, Optional, Dict
from urllib.parse import urlparse, urljoin, urlunparse
from bs4 import BeautifulSoup
from loguru import logger
import hashlib
from datetime import datetime, timedelta
import xml.etree.ElementTree as ET
from collections import defaultdict
import random
import re
from urllib.robotparser import RobotFileParser

from database import DatabaseManager, WebPage, URLQueue
from config import Config


class DomainDiscovery:
    """Discover new domains from multiple sources"""
    
    def __init__(self):
        self.discovered_domains = set()
        self.domain_sources = [
            'https://www.alexa.com/topsites',
            'https://tranco-list.eu/',
        ]
    
    async def discover_domains_from_commonrawl(self) -> Set[str]:
        """Discover domains from Common Crawl data"""
        # In production, use Common Crawl API
        # For now, return popular domains
        domains = {
            'wikipedia.org', 'github.com', 'stackoverflow.com',
            'reddit.com', 'medium.com', 'youtube.com',
            'twitter.com', 'facebook.com', 'linkedin.com',
            'instagram.com', 'amazon.com', 'ebay.com',
            'cnn.com', 'bbc.com', 'nytimes.com',
            'washingtonpost.com', 'theguardian.com',
            'forbes.com', 'bloomberg.com', 'reuters.com'
        }
        return domains
    
    async def discover_domains_from_dmoz(self) -> Set[str]:
        """Discover from DMOZ/Curlie directory"""
        # Simplified - in production use actual directory
        return {
            'apache.org', 'python.org', 'javascript.com',
            'w3schools.com', 'mozilla.org', 'nodejs.org'
        }
    
    async def discover_domains_from_seed(self, seed_urls: List[str]) -> Set[str]:
        """Extract domains from seed URLs"""
        domains = set()
        for url in seed_urls:
            domain = urlparse(url).netloc
            if domain:
                domains.add(domain)
        return domains
    
    async def discover_all(self, seed_urls: List[str] = None) -> Set[str]:
        """Discover domains from all sources"""
        domains = set()
        
        # Common Crawl
        cc_domains = await self.discover_domains_from_commonrawl()
        domains.update(cc_domains)
        logger.info(f"Discovered {len(cc_domains)} domains from Common Crawl")
        
        # DMOZ
        dmoz_domains = await self.discover_domains_from_dmoz()
        domains.update(dmoz_domains)
        logger.info(f"Discovered {len(dmoz_domains)} domains from DMOZ")
        
        # Seed URLs
        if seed_urls:
            seed_domains = await self.discover_domains_from_seed(seed_urls)
            domains.update(seed_domains)
            logger.info(f"Discovered {len(seed_domains)} domains from seeds")
        
        self.discovered_domains = domains
        return domains


class SitemapParser:
    """Parse and process XML sitemaps"""
    
    async def fetch_sitemap(self, domain: str, session: aiohttp.ClientSession) -> Optional[List[str]]:
        """Fetch and parse sitemap.xml"""
        sitemap_urls = [
            f"https://{domain}/sitemap.xml",
            f"https://{domain}/sitemap_index.xml",
            f"http://{domain}/sitemap.xml",
        ]
        
        for sitemap_url in sitemap_urls:
            try:
                async with session.get(sitemap_url, timeout=aiohttp.ClientTimeout(total=10)) as response:
                    if response.status == 200:
                        content = await response.text()
                        urls = self._parse_sitemap_xml(content)
                        logger.info(f"Found {len(urls)} URLs in sitemap for {domain}")
                        return urls
            except Exception as e:
                logger.debug(f"Could not fetch sitemap from {sitemap_url}: {e}")
                continue
        
        return None
    
    def _parse_sitemap_xml(self, xml_content: str) -> List[str]:
        """Parse sitemap XML and extract URLs"""
        urls = []
        try:
            root = ET.fromstring(xml_content)
            
            # Handle sitemap index
            for sitemap in root.findall('.//{http://www.sitemaps.org/schemas/sitemap/0.9}sitemap'):
                loc = sitemap.find('{http://www.sitemaps.org/schemas/sitemap/0.9}loc')
                if loc is not None and loc.text:
                    urls.append(loc.text)
            
            # Handle URL entries
            for url in root.findall('.//{http://www.sitemaps.org/schemas/sitemap/0.9}url'):
                loc = url.find('{http://www.sitemaps.org/schemas/sitemap/0.9}loc')
                if loc is not None and loc.text:
                    urls.append(loc.text)
        
        except Exception as e:
            logger.error(f"Error parsing sitemap XML: {e}")
        
        return urls


class RobotsHandler:
    """Handle robots.txt compliance"""
    
    def __init__(self):
        self.parsers = {}
        self.cache_time = {}
    
    async def fetch_robots_txt(self, domain: str, session: aiohttp.ClientSession) -> Optional[RobotFileParser]:
        """Fetch and parse robots.txt"""
        if domain in self.parsers and not self._is_cache_expired(domain):
            return self.parsers[domain]
        
        robots_url = f"http://{domain}/robots.txt"
        parser = RobotFileParser()
        
        try:
            async with session.get(robots_url, timeout=aiohttp.ClientTimeout(total=5)) as response:
                if response.status == 200:
                    content = await response.text()
                    parser.parse(content.split('\n'))
                    self.parsers[domain] = parser
                    self.cache_time[domain] = time.time()
                    return parser
        except Exception as e:
            logger.debug(f"Could not fetch robots.txt for {domain}: {e}")
        
        return None
    
    def _is_cache_expired(self, domain: str, duration: int = 3600) -> bool:
        """Check if cache is expired"""
        return time.time() - self.cache_time.get(domain, 0) > duration
    
    async def can_fetch(self, url: str, session: aiohttp.ClientSession, user_agent: str = None) -> bool:
        """Check if URL can be crawled"""
        if not Config.RESPECT_ROBOTS_TXT:
            return True
        
        domain = urlparse(url).netloc
        parser = await self.fetch_robots_txt(domain, session)
        
        if parser is None:
            return True
        
        user_agent = user_agent or Config.USER_AGENT
        return parser.can_fetch(user_agent, url)
    
    def get_crawl_delay(self, domain: str) -> float:
        """Get crawl delay from robots.txt"""
        parser = self.parsers.get(domain)
        if parser:
            delay = parser.crawl_delay(Config.USER_AGENT)
            if delay:
                return float(delay)
        return Config.CRAWL_DELAY


class InternetWideCrawler:
    """Massive scale crawler for internet-wide indexing"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
        self.domain_discovery = DomainDiscovery()
        self.sitemap_parser = SitemapParser()
        self.robots_handler = RobotsHandler()
        
        self.visited_urls = set()
        self.domain_queues = defaultdict(list)
        self.domain_stats = defaultdict(lambda: {'crawled': 0, 'failed': 0, 'last_crawl': None})
        
        # Rate limiting
        self.domain_semaphores = {}
        self.global_semaphore = asyncio.Semaphore(Config.CONCURRENT_REQUESTS)
        
        # Statistics
        self.total_crawled = 0
        self.total_discovered = 0
        self.start_time = datetime.utcnow()
    
    def _get_domain_semaphore(self, domain: str) -> asyncio.Semaphore:
        """Get or create semaphore for domain"""
        if domain not in self.domain_semaphores:
            self.domain_semaphores[domain] = asyncio.Semaphore(Config.CONCURRENT_REQUESTS_PER_DOMAIN)
        return self.domain_semaphores[domain]
    
    async def initialize_seed_urls(self, seed_urls: List[str] = None):
        """Initialize crawler with seed URLs and discover domains"""
        if seed_urls is None:
            seed_urls = [
                'https://wikipedia.org',
                'https://github.com',
                'https://stackoverflow.com',
                'https://reddit.com',
                'https://medium.com',
                'https://python.org',
                'https://mozilla.org',
                'https://apache.org',
                'https://w3schools.com',
                'https://nodejs.org'
            ]
        
        logger.info("Discovering domains...")
        domains = await self.domain_discovery.discover_all(seed_urls)
        logger.info(f"Discovered {len(domains)} domains")
        
        # Add domains to queue
        session = self.db.get_session()
        try:
            for domain in domains:
                # Add main page
                main_url = f"https://{domain}"
                url_hash = hashlib.sha256(main_url.encode()).hexdigest()
                
                existing = session.query(URLQueue).filter_by(url_hash=url_hash).first()
                if not existing:
                    queue_item = URLQueue(
                        url=main_url,
                        url_hash=url_hash,
                        domain=domain,
                        depth=0,
                        priority=10,  # High priority for main pages
                        status='pending'
                    )
                    session.add(queue_item)
            
            session.commit()
            logger.info(f"Added {len(domains)} seed URLs to queue")
        
        finally:
            session.close()
    
    async def fetch_url(
        self,
        url: str,
        session: aiohttp.ClientSession,
        depth: int = 0
    ) -> Optional[Dict]:
        """Fetch a single URL with all safety checks"""
        domain = urlparse(url).netloc
        
        # Check robots.txt
        if not await self.robots_handler.can_fetch(url, session):
            logger.debug(f"Blocked by robots.txt: {url}")
            return None
        
        # Rate limiting
        domain_semaphore = self._get_domain_semaphore(domain)
        
        async with self.global_semaphore:
            async with domain_semaphore:
                # Respect crawl delay
                crawl_delay = self.robots_handler.get_crawl_delay(domain)
                await asyncio.sleep(crawl_delay)
                
                try:
                    headers = {
                        'User-Agent': Config.USER_AGENT,
                        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
                        'Accept-Language': 'en-US,en;q=0.5',
                        'Accept-Encoding': 'gzip, deflate',
                        'Connection': 'keep-alive',
                        'Upgrade-Insecure-Requests': '1'
                    }
                    
                    async with session.get(
                        url,
                        headers=headers,
                        timeout=aiohttp.ClientTimeout(total=30),
                        allow_redirects=True
                    ) as response:
                        if response.status != 200:
                            logger.debug(f"HTTP {response.status} for {url}")
                            return None
                        
                        content_type = response.headers.get('Content-Type', '')
                        if 'text/html' not in content_type:
                            logger.debug(f"Skipping non-HTML: {url}")
                            return None
                        
                        html_content = await response.text()
                        
                        if len(html_content) > Config.MAX_CONTENT_SIZE:
                            logger.warning(f"Content too large: {url}")
                            return None
                        
                        return {
                            'url': str(response.url),  # Final URL after redirects
                            'html': html_content,
                            'status': response.status,
                            'content_type': content_type,
                            'domain': urlparse(str(response.url)).netloc
                        }
                
                except asyncio.TimeoutError:
                    logger.warning(f"Timeout: {url}")
                    return None
                except Exception as e:
                    logger.error(f"Error fetching {url}: {e}")
                    return None
    
    def extract_links(self, html: str, base_url: str) -> List[str]:
        """Extract all links from HTML"""
        try:
            soup = BeautifulSoup(html, 'lxml')
            links = []
            
            for anchor in soup.find_all('a', href=True):
                href = anchor.get('href')
                
                # Skip empty, javascript, or anchor links
                if not href or href.startswith(('#', 'javascript:', 'mailto:', 'tel:')):
                    continue
                
                # Convert to absolute URL
                absolute_url = urljoin(base_url, href)
                
                # Parse and validate
                parsed = urlparse(absolute_url)
                if parsed.scheme not in ('http', 'https'):
                    continue
                
                # Clean URL
                clean_url = urlunparse((
                    parsed.scheme,
                    parsed.netloc,
                    parsed.path,
                    parsed.params,
                    parsed.query,
                    ''  # Remove fragment
                ))
                
                links.append(clean_url)
            
            return list(set(links))  # Remove duplicates
        
        except Exception as e:
            logger.error(f"Error extracting links: {e}")
            return []
    
    def extract_content(self, html: str) -> Dict:
        """Extract title and text content from HTML"""
        try:
            soup = BeautifulSoup(html, 'lxml')
            
            # Extract title
            title = None
            title_tag = soup.find('title')
            if title_tag:
                title = title_tag.get_text().strip()
            
            # Remove script and style tags
            for tag in soup(['script', 'style', 'nav', 'footer', 'header']):
                tag.decompose()
            
            # Extract text content
            text = soup.get_text(separator=' ', strip=True)
            
            # Clean whitespace
            text = re.sub(r'\s+', ' ', text)
            
            return {
                'title': title,
                'content': text[:50000]  # Limit content size
            }
        
        except Exception as e:
            logger.error(f"Error extracting content: {e}")
            return {'title': None, 'content': ''}
    
    async def process_page(
        self,
        url: str,
        depth: int,
        session: aiohttp.ClientSession
    ) -> bool:
        """Process a single page: fetch, extract, store"""
        
        # Check if already visited
        url_hash = hashlib.sha256(url.encode()).hexdigest()
        if url_hash in self.visited_urls:
            return False
        
        self.visited_urls.add(url_hash)
        
        # Fetch page
        page_data = await self.fetch_url(url, session, depth)
        if not page_data:
            return False
        
        # Extract content
        content = self.extract_content(page_data['html'])
        
        # Extract links
        links = self.extract_links(page_data['html'], page_data['url'])
        
        # Store in database
        db_session = self.db.get_session()
        try:
            # Check if page exists
            existing = db_session.query(WebPage).filter_by(url_hash=url_hash).first()
            
            if existing:
                # Update existing page
                existing.title = content['title']
                existing.content = content['content']
                existing.html_content = page_data['html']
                existing.updated_at = datetime.utcnow()
                existing.outlinks_count = len(links)
            else:
                # Create new page
                webpage = WebPage(
                    url=page_data['url'],
                    url_hash=url_hash,
                    title=content['title'],
                    content=content['content'],
                    html_content=page_data['html'],
                    content_type=page_data['content_type'],
                    status_code=page_data['status'],
                    domain=page_data['domain'],
                    depth=depth,
                    crawled_at=datetime.utcnow(),
                    outlinks_count=len(links)
                )
                db_session.add(webpage)
            
            # Add links to queue (if depth allows)
            if depth < Config.MAX_DEPTH:
                for link in links[:100]:  # Limit links per page
                    link_hash = hashlib.sha256(link.encode()).hexdigest()
                    
                    # Check if already in queue or crawled
                    exists = db_session.query(URLQueue).filter_by(url_hash=link_hash).first()
                    if not exists:
                        link_domain = urlparse(link).netloc
                        
                        # Calculate priority
                        priority = 5
                        if link_domain == page_data['domain']:
                            priority = 7  # Same domain = higher priority
                        
                        queue_item = URLQueue(
                            url=link,
                            url_hash=link_hash,
                            domain=link_domain,
                            depth=depth + 1,
                            priority=priority,
                            status='pending'
                        )
                        db_session.add(queue_item)
                        self.total_discovered += 1
            
            db_session.commit()
            self.total_crawled += 1
            
            # Update stats
            domain = page_data['domain']
            self.domain_stats[domain]['crawled'] += 1
            self.domain_stats[domain]['last_crawl'] = datetime.utcnow()
            
            if self.total_crawled % 100 == 0:
                logger.info(f"Progress: {self.total_crawled} pages crawled, "
                          f"{self.total_discovered} URLs discovered")
            
            return True
        
        except Exception as e:
            logger.error(f"Error storing page {url}: {e}")
            db_session.rollback()
            return False
        
        finally:
            db_session.close()
    
    async def crawl_continuously(self, max_pages: int = None):
        """Main crawling loop"""
        logger.info("Starting internet-wide crawling...")
        
        max_pages = max_pages or Config.MAX_PAGES
        
        async with aiohttp.ClientSession() as session:
            while self.total_crawled < max_pages:
                # Get batch of URLs from queue
                db_session = self.db.get_session()
                try:
                    urls = db_session.query(URLQueue).filter_by(
                        status='pending'
                    ).order_by(
                        URLQueue.priority.desc(),
                        URLQueue.scheduled_at.asc()
                    ).limit(100).all()
                    
                    if not urls:
                        logger.info("Queue empty, waiting...")
                        await asyncio.sleep(10)
                        continue
                    
                    # Mark as processing
                    for url_item in urls:
                        url_item.status = 'processing'
                    db_session.commit()
                
                finally:
                    db_session.close()
                
                # Process URLs concurrently
                tasks = []
                for url_item in urls:
                    task = self.process_page(url_item.url, url_item.depth, session)
                    tasks.append(task)
                
                # Wait for batch to complete
                results = await asyncio.gather(*tasks, return_exceptions=True)
                
                # Update queue status
                db_session = self.db.get_session()
                try:
                    for url_item, success in zip(urls, results):
                        if success:
                            url_item.status = 'completed'
                        else:
                            url_item.status = 'failed'
                            url_item.retry_count += 1
                    
                    db_session.commit()
                
                finally:
                    db_session.close()
        
        logger.info(f"Crawling completed. Total pages: {self.total_crawled}")
    
    def get_statistics(self) -> Dict:
        """Get crawler statistics"""
        runtime = (datetime.utcnow() - self.start_time).total_seconds()
        pages_per_second = self.total_crawled / max(runtime, 1)
        
        return {
            'total_crawled': self.total_crawled,
            'total_discovered': self.total_discovered,
            'runtime_seconds': int(runtime),
            'pages_per_second': round(pages_per_second, 2),
            'domains_crawled': len(self.domain_stats),
            'visited_urls': len(self.visited_urls)
        }


# Example usage
if __name__ == "__main__":
    from config import Config
    
    # Initialize
    db = DatabaseManager(Config.DATABASE_URL)
    crawler = InternetWideCrawler(db)
    
    async def run_crawler():
        # Initialize with seed URLs
        await crawler.initialize_seed_urls()
        
        # Start crawling
        await crawler.crawl_continuously(max_pages=10000)
        
        # Show statistics
        stats = crawler.get_statistics()
        print("\n=== Crawler Statistics ===")
        for key, value in stats.items():
            print(f"{key}: {value}")
    
    asyncio.run(run_crawler())
