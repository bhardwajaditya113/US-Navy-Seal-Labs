"""
Database models and connection management for the search engine
"""
from sqlalchemy import create_engine, Column, String, Text, DateTime, BigInteger, Integer, Boolean, Index
from sqlalchemy.dialects import sqlite
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
from datetime import datetime
import hashlib

Base = declarative_base()

class WebPage(Base):
    """Model for storing crawled web pages"""
    __tablename__ = 'web_pages'
    
    # Use Integer for SQLite compatibility, BigInteger for PostgreSQL
    id = Column(BigInteger().with_variant(Integer(), "sqlite"), primary_key=True, autoincrement=True)
    url = Column(String(2048), unique=True, nullable=False, index=True)
    url_hash = Column(String(64), unique=True, nullable=False, index=True)
    title = Column(Text)
    content = Column(Text)
    content_hash = Column(String(64), index=True)
    html_content = Column(Text)
    content_type = Column(String(100))
    status_code = Column(Integer)
    
    # Metadata
    domain = Column(String(255), index=True)
    depth = Column(Integer, default=0)
    is_deep_web = Column(Boolean, default=False)
    is_dark_web = Column(Boolean, default=False)
    
    # Timestamps
    crawled_at = Column(DateTime, default=datetime.utcnow, index=True)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)
    
    # Links
    inlinks_count = Column(Integer, default=0)
    outlinks_count = Column(Integer, default=0)
    
    # Indexes for performance
    __table_args__ = (
        Index('idx_domain_crawled', 'domain', 'crawled_at'),
        Index('idx_content_hash', 'content_hash'),
    )
    
    @staticmethod
    def generate_url_hash(url):
        """Generate SHA256 hash for URL"""
        return hashlib.sha256(url.encode()).hexdigest()

class URLQueue(Base):
    """Model for managing URL crawl queue"""
    __tablename__ = 'url_queue'
    
    # Use Integer for SQLite compatibility, BigInteger for PostgreSQL
    id = Column(BigInteger().with_variant(Integer(), "sqlite"), primary_key=True, autoincrement=True, nullable=False)
    url = Column(String(2048), unique=True, nullable=False, index=True)
    url_hash = Column(String(64), unique=True, nullable=False, index=True)
    domain = Column(String(255), index=True)
    depth = Column(Integer, default=0)
    priority = Column(Integer, default=0)  # Higher = more important
    status = Column(String(20), default='pending', index=True)  # pending, processing, completed, failed
    retry_count = Column(Integer, default=0)
    scheduled_at = Column(DateTime, default=datetime.utcnow, index=True)
    created_at = Column(DateTime, default=datetime.utcnow)
    
    # Deep web specific
    is_deep_web = Column(Boolean, default=False)
    form_data = Column(Text)  # JSON string for form submissions
    
    # Dark web specific
    is_dark_web = Column(Boolean, default=False)
    onion_address = Column(String(255))

class CrawlStats(Base):
    """Model for tracking crawl statistics"""
    __tablename__ = 'crawl_stats'
    
    # Use Integer for SQLite compatibility, BigInteger for PostgreSQL
    id = Column(BigInteger().with_variant(Integer(), "sqlite"), primary_key=True, autoincrement=True)
    domain = Column(String(255), index=True)
    total_pages = Column(BigInteger, default=0)
    successful_crawls = Column(BigInteger, default=0)
    failed_crawls = Column(BigInteger, default=0)
    last_crawled = Column(DateTime)
    updated_at = Column(DateTime, default=datetime.utcnow, onupdate=datetime.utcnow)

class DatabaseManager:
    """Database connection and session management"""
    
    def __init__(self, database_url):
        # SQLite requires special configuration
        if database_url.startswith("sqlite"):
            self.engine = create_engine(
                database_url,
                connect_args={"check_same_thread": False},
                pool_pre_ping=True,
                echo=False
            )
        else:
            # PostgreSQL configuration
            self.engine = create_engine(database_url, pool_size=20, max_overflow=40, echo=False)
        self.SessionLocal = sessionmaker(bind=self.engine)
    
    def get_session(self):
        """Get a database session"""
        return self.SessionLocal()
    
    def create_tables(self):
        """Create database tables"""
        Base.metadata.create_all(self.engine)
    
    def init_database(self):
        """Initialize database tables (alias for create_tables)"""
        self.create_tables()
        print("Database initialized successfully")

