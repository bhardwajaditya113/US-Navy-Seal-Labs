"""
Show what pages you have indexed - REAL INTERNET DATA
"""
from database import DatabaseManager, WebPage
from config import Config
from loguru import logger

def show_indexed_pages():
    """Show what pages are actually in the index"""
    db = DatabaseManager(Config.DATABASE_URL)
    session = db.get_session()
    
    try:
        pages = session.query(WebPage).order_by(WebPage.crawled_at.desc()).limit(50).all()
        
        print("\n" + "=" * 80)
        print("🌐 PAGES IN YOUR SEARCH INDEX (Real Internet Data)")
        print("=" * 80)
        print(f"\nTotal: {len(pages)} pages shown\n")
        
        for i, page in enumerate(pages, 1):
            print(f"{i}. {page.title or 'Untitled'}")
            print(f"   URL: {page.url}")
            print(f"   Domain: {page.domain}")
            print(f"   Content length: {len(page.content) if page.content else 0:,} characters")
            print(f"   Crawled: {page.crawled_at}")
            if page.content:
                # Show first 150 chars of content
                preview = page.content[:150].replace('\n', ' ')
                print(f"   Preview: {preview}...")
            print()
        
        print("=" * 80)
        print("✅ These are REAL pages from REAL websites on the INTERNET")
        print("   You can now search this content!")
        print("=" * 80)
        
    finally:
        session.close()


if __name__ == "__main__":
    show_indexed_pages()
