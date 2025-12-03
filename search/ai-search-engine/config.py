"""
Configuration file for the search engine crawler
"""
import os
from dotenv import load_dotenv

load_dotenv()

class Config:
    # Crawler Settings - Optimized for Internet Scale (Google/Baidu/Perplexity style)
    MAX_PAGES = 120_000_000_000  # 120 billion pages target
    MAX_DEPTH = 15  # Increased depth for comprehensive coverage
    CRAWL_DELAY = 0.3  # Optimized for internet-wide crawling
    CONCURRENT_REQUESTS = 2000  # High concurrency for all domains
    CONCURRENT_REQUESTS_PER_DOMAIN = 10  # More per domain
    MAX_PAGES_PER_DOMAIN = 1000  # Crawl more pages per domain
    
    # Domain Discovery
    DISCOVERY_ENABLED = True
    DISCOVERY_INTERVAL = 3600  # Discover new domains every hour
    MIN_DOMAIN_PRIORITY = 1  # Minimum priority for discovered domains
    
    # AI Search Settings
    AI_MODEL = "all-MiniLM-L6-v2"  # Lightweight but powerful
    SEMANTIC_THRESHOLD = 0.3  # Minimum similarity for semantic search
    HYBRID_SEMANTIC_WEIGHT = 0.7  # Weight for semantic in hybrid search
    ENABLE_AI_SEARCH = True
    
    # User Agent
    USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36"
    
    # Database Configuration
    # Default to SQLite for easy setup, can override with .env
    DATABASE_URL = os.getenv("DATABASE_URL", "sqlite:///./search_engine.db")
    REDIS_URL = os.getenv("REDIS_URL", "redis://localhost:6379/0")
    ELASTICSEARCH_URL = os.getenv("ELASTICSEARCH_URL", "http://localhost:9200")
    MONGODB_URL = os.getenv("MONGODB_URL", "mongodb://localhost:27017/searchdb")
    
    # Tor/Dark Web Configuration
    TOR_ENABLED = os.getenv("TOR_ENABLED", "false").lower() == "true"
    TOR_PROXY = "socks5://127.0.0.1:9050"
    TOR_CONTROL_PORT = 9051
    TOR_PASSWORD = os.getenv("TOR_PASSWORD", "")
    
    # Deep Web Settings
    DEEP_WEB_ENABLED = True
    FORM_SUBMISSION_ENABLED = True
    JAVASCRIPT_RENDERING = True
    
    # Storage
    CONTENT_STORAGE_PATH = os.getenv("CONTENT_STORAGE_PATH", "./storage/content")
    INDEX_STORAGE_PATH = os.getenv("INDEX_STORAGE_PATH", "./storage/index")
    
    # Rate Limiting
    RATE_LIMIT_PER_DOMAIN = 10  # requests per minute per domain
    RATE_LIMIT_GLOBAL = 1000  # requests per minute globally
    
    # Content Filters
    MAX_CONTENT_SIZE = 50 * 1024 * 1024  # 50MB max page size
    ALLOWED_CONTENT_TYPES = [
        'text/html',
        'text/plain',
        'application/pdf',
        'application/json',
        'text/xml',
        'application/xml'
    ]
    
    # Robots.txt respect
    RESPECT_ROBOTS_TXT = True
    
    # Logging
    LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")
    LOG_FILE = "crawler.log"

