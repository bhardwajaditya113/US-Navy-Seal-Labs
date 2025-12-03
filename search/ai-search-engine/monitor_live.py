"""
Live monitoring dashboard - Watch your search engine grow in real-time
"""
import time
from database import DatabaseManager, URLQueue, WebPage
from config import Config
from datetime import datetime
import os

def clear_screen():
    """Clear terminal screen"""
    os.system('cls' if os.name == 'nt' else 'clear')

def show_live_stats():
    """Show live statistics"""
    db = DatabaseManager(Config.DATABASE_URL)
    
    print("\n" + "=" * 80)
    print("🔴 LIVE MONITORING - Your Search Engine is Growing!")
    print("=" * 80)
    print("Press Ctrl+C to stop monitoring\n")
    
    start_time = datetime.now()
    last_count = 0
    
    try:
        while True:
            session = db.get_session()
            try:
                # Get counts
                total_pages = session.query(WebPage).count()
                total_urls = session.query(URLQueue).count()
                pending_urls = session.query(URLQueue).filter_by(status='pending').count()
                completed_urls = session.query(URLQueue).filter_by(status='completed').count()
                domains = session.query(WebPage.domain).distinct().count()
                
                # Calculate growth rate
                pages_added = total_pages - last_count
                last_count = total_pages
                
                # Get latest pages
                latest = (session.query(WebPage)
                         .order_by(WebPage.crawled_at.desc())
                         .limit(5)
                         .all())
                
                # Calculate runtime
                runtime = datetime.now() - start_time
                hours = runtime.seconds // 3600
                minutes = (runtime.seconds % 3600) // 60
                seconds = runtime.seconds % 60
                
                # Calculate rate
                if runtime.seconds > 0:
                    pages_per_minute = (total_pages / runtime.seconds) * 60
                else:
                    pages_per_minute = 0
                
                # Display
                clear_screen()
                print("\n" + "=" * 80)
                print("🔴 LIVE MONITORING - Your Search Engine is Growing!")
                print("=" * 80)
                print(f"Runtime: {hours:02d}:{minutes:02d}:{seconds:02d}")
                print(f"Current Time: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}")
                print()
                
                print("📊 CURRENT STATUS:")
                print("-" * 80)
                print(f"  Indexed Pages:    {total_pages:,} pages")
                print(f"  Unique Domains:   {domains:,} domains")
                print(f"  URLs in Queue:    {total_urls:,} URLs")
                print(f"  Pending:          {pending_urls:,} URLs")
                print(f"  Completed:        {completed_urls:,} URLs")
                print()
                
                print("📈 GROWTH RATE:")
                print("-" * 80)
                print(f"  Last update:      +{pages_added} pages")
                print(f"  Average rate:     {pages_per_minute:.2f} pages/minute")
                print(f"  Estimated/hour:   {pages_per_minute * 60:.0f} pages/hour")
                print(f"  Estimated/day:    {pages_per_minute * 60 * 24:.0f} pages/day")
                print()
                
                print("🆕 LATEST INDEXED PAGES:")
                print("-" * 80)
                for i, page in enumerate(latest, 1):
                    title = page.title[:60] if page.title else "Untitled"
                    print(f"  {i}. {title}")
                    print(f"     {page.url[:70]}")
                print()
                
                print("🎯 MILESTONES:")
                print("-" * 80)
                milestones = [
                    (100, "Basic functionality"),
                    (1000, "Useful for specific searches"),
                    (10000, "Domain-specific searches work well"),
                    (100000, "General searches become viable"),
                    (1000000, "Competitive with niche engines")
                ]
                
                for milestone, desc in milestones:
                    if total_pages >= milestone:
                        status = "✅"
                    else:
                        remaining = milestone - total_pages
                        eta_minutes = remaining / pages_per_minute if pages_per_minute > 0 else 999999
                        status = f"⏱️  ({remaining:,} to go, ~{eta_minutes:.0f} min)"
                    print(f"  {milestone:,} pages - {desc}: {status}")
                
                print()
                print("=" * 80)
                print("💡 Tip: Open http://localhost:5000 to start searching!")
                print("Press Ctrl+C to stop monitoring")
                print("=" * 80)
                
            finally:
                session.close()
            
            # Wait 5 seconds
            time.sleep(5)
            
    except KeyboardInterrupt:
        print("\n\n✅ Monitoring stopped")
        print(f"Final count: {total_pages:,} pages indexed")
        print("Crawler is still running in the background!")
        print()


if __name__ == "__main__":
    show_live_stats()
