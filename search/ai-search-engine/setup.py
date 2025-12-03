"""
Production setup script
Initialize database and seed with real internet domains
"""
import asyncio
from database import DatabaseManager
from config import Config
from loguru import logger
import sys

async def main():
    """Setup production environment"""
    logger.info("=" * 80)
    logger.info("PRODUCTION SETUP - AI Search Engine")
    logger.info("=" * 80)
    
    # Initialize database
    logger.info("\n[1/2] Initializing database...")
    db = DatabaseManager(Config.DATABASE_URL)
    
    try:
        db.create_tables()
        logger.info("✓ Database tables created")
    except Exception as e:
        logger.error(f"Database setup failed: {e}")
        sys.exit(1)
    
    # Seed with top domains
    logger.info("\n[2/2] Seeding with real internet domains...")
    
    # Top 100 most important domains
    top_domains = [
        # Search & Social
        'google.com', 'youtube.com', 'facebook.com', 'twitter.com', 'instagram.com',
        'linkedin.com', 'reddit.com', 'pinterest.com', 'tiktok.com', 'snapchat.com',
        
        # News & Media
        'bbc.com', 'cnn.com', 'nytimes.com', 'theguardian.com', 'washingtonpost.com',
        'reuters.com', 'bloomberg.com', 'forbes.com', 'wsj.com', 'npr.org',
        
        # E-commerce
        'amazon.com', 'ebay.com', 'alibaba.com', 'walmart.com', 'etsy.com',
        
        # Tech & Dev
        'github.com', 'stackoverflow.com', 'developer.mozilla.org', 'w3schools.com',
        'python.org', 'nodejs.org', 'reactjs.org', 'microsoft.com', 'apple.com',
        
        # Reference & Education
        'wikipedia.org', 'dictionary.com', 'britannica.com', 'coursera.org',
        'khanacademy.org', 'mit.edu', 'stanford.edu', 'harvard.edu',
        
        # Entertainment
        'netflix.com', 'spotify.com', 'twitch.tv', 'imdb.com', 'rottentomatoes.com',
        
        # Business & Finance
        'paypal.com', 'chase.com', 'wellsfargo.com', 'bankofamerica.com',
        
        # Travel
        'booking.com', 'airbnb.com', 'tripadvisor.com', 'expedia.com',
        
        # Health
        'webmd.com', 'mayoclinic.org', 'healthline.com', 'nih.gov', 'cdc.gov',
    ]
    
    session = db.get_session()
    try:
        from database import URLQueue
        import hashlib
        
        added = 0
        for domain in top_domains:
            for scheme in ['https', 'http']:
                url = f"{scheme}://{domain}"
                url_hash = hashlib.sha256(url.encode()).hexdigest()
                
                existing = session.query(URLQueue).filter_by(url_hash=url_hash).first()
                if not existing:
                    priority = 100 - (top_domains.index(domain) // 10)
                    queue_item = URLQueue(
                        url=url,
                        url_hash=url_hash,
                        domain=domain,
                        depth=0,
                        priority=max(priority, 1),
                        status='pending'
                    )
                    session.add(queue_item)
                    added += 1
        
        session.commit()
        
        total_urls = session.query(URLQueue).count()
        domains_count = session.query(URLQueue.domain).distinct().count()
        
        logger.info(f"✓ Added {added} URLs")
        logger.info(f"✓ Total URLs in queue: {total_urls}")
        logger.info(f"✓ Unique domains: {domains_count}")
        
    finally:
        session.close()
    
    logger.info("\n" + "=" * 80)
    logger.info("✅ SETUP COMPLETE!")
    logger.info("=" * 80)
    logger.info("\nNext steps:")
    logger.info("1. Run web app: python simple_search_app.py")
    logger.info("2. Run crawler: python fast_crawler.py 1000")
    logger.info("3. Open browser: http://localhost:5000")
    logger.info("=" * 80)


if __name__ == "__main__":
    asyncio.run(main())
