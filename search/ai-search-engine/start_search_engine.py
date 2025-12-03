"""
Complete Enterprise Search Engine Startup Script
Initializes database, starts crawler, and launches web interface
"""
import asyncio
import sys
import os
from pathlib import Path
from loguru import logger
from datetime import datetime
import argparse

# Add project to path
sys.path.insert(0, str(Path(__file__).parent))

from database import DatabaseManager
from enterprise_search_engine import EnterpriseSearchEngine
from internet_wide_crawler import InternetWideCrawler
from config import Config


class SearchEngineManager:
    """Manage the entire search engine system"""
    
    def __init__(self):
        self.db = None
        self.search_engine = None
        self.crawler = None
        
    def initialize_database(self):
        """Initialize database with tables"""
        logger.info("Initializing database...")
        
        try:
            self.db = DatabaseManager(Config.DATABASE_URL)
            self.db.create_tables()
            logger.info("✓ Database initialized successfully")
            return True
        except Exception as e:
            logger.error(f"✗ Database initialization failed: {e}")
            return False
    
    def initialize_search_engine(self):
        """Initialize search engine"""
        logger.info("Initializing search engine...")
        
        try:
            self.search_engine = EnterpriseSearchEngine(self.db)
            logger.info("✓ Search engine initialized")
            logger.info(f"  AI features: {'Enabled' if self.search_engine.semantic_engine.model else 'Disabled'}")
            return True
        except Exception as e:
            logger.error(f"✗ Search engine initialization failed: {e}")
            return False
    
    def initialize_crawler(self):
        """Initialize crawler"""
        logger.info("Initializing crawler...")
        
        try:
            self.crawler = InternetWideCrawler(self.db)
            logger.info("✓ Crawler initialized")
            return True
        except Exception as e:
            logger.error(f"✗ Crawler initialization failed: {e}")
            return False
    
    async def seed_initial_data(self):
        """Seed initial URLs and start discovery"""
        logger.info("Seeding initial data...")
        
        try:
            await self.crawler.initialize_seed_urls()
            logger.info("✓ Initial seed URLs added")
            return True
        except Exception as e:
            logger.error(f"✗ Seeding failed: {e}")
            return False
    
    async def start_crawler(self, max_pages: int = 1000):
        """Start the crawler"""
        logger.info(f"Starting crawler (target: {max_pages} pages)...")
        
        try:
            # Run crawler in background
            crawler_task = asyncio.create_task(
                self.crawler.crawl_continuously(max_pages)
            )
            logger.info("✓ Crawler started successfully")
            return crawler_task
        except Exception as e:
            logger.error(f"✗ Crawler start failed: {e}")
            return None
    
    def start_web_interface(self, host='0.0.0.0', port=5000):
        """Start Flask web interface"""
        logger.info(f"Starting web interface on {host}:{port}...")
        
        try:
            from production_app import app
            app.run(host=host, port=port, debug=False)
        except Exception as e:
            logger.error(f"✗ Web interface failed: {e}")
    
    def get_status(self):
        """Get current system status"""
        status = {
            'timestamp': datetime.utcnow().isoformat(),
            'database': 'Connected' if self.db else 'Not initialized',
            'search_engine': 'Ready' if self.search_engine else 'Not initialized',
            'crawler': 'Ready' if self.crawler else 'Not initialized',
        }
        
        if self.search_engine:
            try:
                stats = self.search_engine.get_statistics()
                status['indexed_pages'] = stats['total_pages_indexed']
                status['indexed_domains'] = stats['total_domains']
            except:
                pass
        
        if self.crawler:
            try:
                stats = self.crawler.get_statistics()
                status['crawled_pages'] = stats['total_crawled']
                status['discovered_urls'] = stats['total_discovered']
            except:
                pass
        
        return status


async def setup_complete_system():
    """Complete system setup"""
    logger.info("=" * 60)
    logger.info("ENTERPRISE SEARCH ENGINE - Complete Setup")
    logger.info("=" * 60)
    logger.info("")
    
    manager = SearchEngineManager()
    
    # Step 1: Database
    logger.info("[1/5] Database Setup")
    if not manager.initialize_database():
        logger.error("Setup failed at database initialization")
        return False
    logger.info("")
    
    # Step 2: Search Engine
    logger.info("[2/5] Search Engine Initialization")
    if not manager.initialize_search_engine():
        logger.error("Setup failed at search engine initialization")
        return False
    logger.info("")
    
    # Step 3: Crawler
    logger.info("[3/5] Crawler Initialization")
    if not manager.initialize_crawler():
        logger.error("Setup failed at crawler initialization")
        return False
    logger.info("")
    
    # Step 4: Seed Data
    logger.info("[4/5] Seeding Initial Data")
    if not await manager.seed_initial_data():
        logger.error("Setup failed at data seeding")
        return False
    logger.info("")
    
    # Step 5: Status
    logger.info("[5/5] System Status")
    status = manager.get_status()
    for key, value in status.items():
        logger.info(f"  {key}: {value}")
    logger.info("")
    
    logger.info("=" * 60)
    logger.info("✓ SETUP COMPLETE!")
    logger.info("=" * 60)
    logger.info("")
    logger.info("Next steps:")
    logger.info("  1. Start crawler: python start_search_engine.py --mode crawler")
    logger.info("  2. Start web UI: python start_search_engine.py --mode web")
    logger.info("  3. Or start both: python start_search_engine.py --mode all")
    logger.info("")
    
    return manager


async def run_crawler_mode(manager, max_pages):
    """Run in crawler-only mode"""
    logger.info("Starting in CRAWLER mode...")
    crawler_task = await manager.start_crawler(max_pages)
    
    if crawler_task:
        try:
            await crawler_task
        except KeyboardInterrupt:
            logger.info("Crawler stopped by user")
        except Exception as e:
            logger.error(f"Crawler error: {e}")


def run_web_mode(manager, host, port):
    """Run in web interface mode"""
    logger.info("Starting in WEB mode...")
    logger.info(f"Open your browser to: http://{host}:{port}")
    manager.start_web_interface(host, port)


async def run_all_mode(manager, max_pages, host, port):
    """Run both crawler and web interface"""
    logger.info("Starting in ALL mode (crawler + web)...")
    
    # Start crawler in background
    crawler_task = await manager.start_crawler(max_pages)
    
    # Start web interface (blocking)
    logger.info(f"Open your browser to: http://{host}:{port}")
    
    try:
        # Run web interface in a way that allows crawler to continue
        manager.start_web_interface(host, port)
    except KeyboardInterrupt:
        logger.info("System stopped by user")


async def main():
    """Main entry point"""
    parser = argparse.ArgumentParser(description='Enterprise Search Engine')
    parser.add_argument(
        '--mode',
        choices=['setup', 'crawler', 'web', 'all', 'status'],
        default='setup',
        help='Operation mode'
    )
    parser.add_argument(
        '--max-pages',
        type=int,
        default=1000,
        help='Maximum pages to crawl (crawler mode)'
    )
    parser.add_argument(
        '--host',
        default='0.0.0.0',
        help='Web interface host'
    )
    parser.add_argument(
        '--port',
        type=int,
        default=5000,
        help='Web interface port'
    )
    
    args = parser.parse_args()
    
    # Configure logging
    logger.remove()
    logger.add(
        sys.stdout,
        format="<green>{time:HH:mm:ss}</green> | <level>{level: <8}</level> | <level>{message}</level>",
        level="INFO"
    )
    logger.add(
        "search_engine.log",
        rotation="100 MB",
        retention="10 days",
        level="DEBUG"
    )
    
    if args.mode == 'setup':
        # Setup mode
        manager = await setup_complete_system()
        
    elif args.mode == 'status':
        # Status mode
        manager = SearchEngineManager()
        manager.initialize_database()
        manager.initialize_search_engine()
        manager.initialize_crawler()
        
        status = manager.get_status()
        
        logger.info("=" * 60)
        logger.info("SYSTEM STATUS")
        logger.info("=" * 60)
        for key, value in status.items():
            logger.info(f"  {key}: {value}")
        logger.info("=" * 60)
        
    elif args.mode == 'crawler':
        # Crawler mode
        manager = SearchEngineManager()
        manager.initialize_database()
        manager.initialize_crawler()
        await run_crawler_mode(manager, args.max_pages)
        
    elif args.mode == 'web':
        # Web mode
        manager = SearchEngineManager()
        manager.initialize_database()
        manager.initialize_search_engine()
        run_web_mode(manager, args.host, args.port)
        
    elif args.mode == 'all':
        # All mode
        manager = SearchEngineManager()
        manager.initialize_database()
        manager.initialize_search_engine()
        manager.initialize_crawler()
        await run_all_mode(manager, args.max_pages, args.host, args.port)


if __name__ == '__main__':
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        logger.info("\nShutdown requested by user")
    except Exception as e:
        logger.error(f"Fatal error: {e}")
        sys.exit(1)
