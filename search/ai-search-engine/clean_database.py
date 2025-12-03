"""
Clean database and restart with ONLY real domains
"""
from database import DatabaseManager, URLQueue
from config import Config
from loguru import logger

def clean_and_restart():
    """Remove fake domains and keep only real ones"""
    logger.info("=" * 80)
    logger.info("CLEANING DATABASE - Removing fake domains")
    logger.info("=" * 80)
    
    db = DatabaseManager(Config.DATABASE_URL)
    session = db.get_session()
    
    try:
        # Get all URLs
        all_urls = session.query(URLQueue).all()
        
        # Filter out fake "site#.com" domains
        fake_count = 0
        for url_item in all_urls:
            if 'site' in url_item.domain and url_item.domain.startswith('site'):
                try:
                    # Check if it's like site123.com
                    parts = url_item.domain.replace('site', '').replace('.com', '')
                    if parts.isdigit():
                        session.delete(url_item)
                        fake_count += 1
                except:
                    pass
        
        session.commit()
        
        # Count remaining
        real_urls = session.query(URLQueue).count()
        real_domains = session.query(URLQueue.domain).distinct().count()
        
        logger.info(f"✓ Removed {fake_count:,} fake domain URLs")
        logger.info(f"✓ Remaining: {real_urls:,} URLs from {real_domains:,} REAL domains")
        logger.info("=" * 80)
        
        # Show some real domains
        sample_domains = (session.query(URLQueue.domain)
                         .distinct()
                         .limit(20)
                         .all())
        
        logger.info("\nSample of REAL domains ready to crawl:")
        for i, (domain,) in enumerate(sample_domains, 1):
            logger.info(f"  {i}. {domain}")
        
        logger.info("\n" + "=" * 80)
        logger.info("READY TO CRAWL REAL INTERNET")
        logger.info("=" * 80)
        logger.info("Run: python fast_crawler.py 10000")
        logger.info("=" * 80)
        
    finally:
        session.close()


if __name__ == "__main__":
    clean_and_restart()
