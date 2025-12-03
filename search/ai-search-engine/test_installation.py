"""
Test Script - Verify Installation and Configuration
"""
import sys
from pathlib import Path

def test_python_version():
    """Test Python version"""
    print("Testing Python version...")
    version = sys.version_info
    if version.major >= 3 and version.minor >= 9:
        print(f"✓ Python {version.major}.{version.minor}.{version.micro} (OK)")
        return True
    else:
        print(f"✗ Python {version.major}.{version.minor}.{version.micro} (Need 3.9+)")
        return False

def test_imports():
    """Test required imports"""
    print("\nTesting required packages...")
    
    packages = {
        'flask': 'Flask',
        'sqlalchemy': 'SQLAlchemy',
        'aiohttp': 'aiohttp',
        'bs4': 'BeautifulSoup4',
        'loguru': 'loguru',
        'numpy': 'numpy',
        'sklearn': 'scikit-learn'
    }
    
    optional_packages = {
        'sentence_transformers': 'sentence-transformers',
        'torch': 'torch'
    }
    
    success = True
    for module, package in packages.items():
        try:
            __import__(module)
            print(f"✓ {package}")
        except ImportError:
            print(f"✗ {package} (REQUIRED - run: pip install {package})")
            success = False
    
    print("\nOptional AI packages:")
    for module, package in optional_packages.items():
        try:
            __import__(module)
            print(f"✓ {package} (AI features available)")
        except ImportError:
            print(f"⚠ {package} (Optional - AI features disabled)")
    
    return success

def test_files():
    """Test if required files exist"""
    print("\nTesting project files...")
    
    required_files = [
        'config.py',
        'database.py',
        'enterprise_search_engine.py',
        'internet_wide_crawler.py',
        'production_app.py',
        'start_search_engine.py',
        'requirements.txt',
        'templates/search.html'
    ]
    
    success = True
    for file in required_files:
        path = Path(file)
        if path.exists():
            print(f"✓ {file}")
        else:
            print(f"✗ {file} (MISSING)")
            success = False
    
    return success

def test_database_connection():
    """Test database connection"""
    print("\nTesting database configuration...")
    
    try:
        from config import Config
        from database import DatabaseManager
        
        db = DatabaseManager(Config.DATABASE_URL)
        print(f"✓ Database URL: {Config.DATABASE_URL}")
        
        # Try to create tables
        db.create_tables()
        print("✓ Database tables created successfully")
        
        return True
    except Exception as e:
        print(f"✗ Database error: {e}")
        return False

def test_search_engine():
    """Test search engine initialization"""
    print("\nTesting search engine initialization...")
    
    try:
        from database import DatabaseManager
        from enterprise_search_engine import EnterpriseSearchEngine
        from config import Config
        
        db = DatabaseManager(Config.DATABASE_URL)
        search_engine = EnterpriseSearchEngine(db)
        
        print("✓ Search engine initialized")
        
        if search_engine.semantic_engine.model:
            print("✓ AI features enabled (sentence-transformers loaded)")
        else:
            print("⚠ AI features disabled (install sentence-transformers for full features)")
        
        return True
    except Exception as e:
        print(f"✗ Search engine error: {e}")
        return False

def test_crawler():
    """Test crawler initialization"""
    print("\nTesting crawler initialization...")
    
    try:
        from database import DatabaseManager
        from internet_wide_crawler import InternetWideCrawler
        from config import Config
        
        db = DatabaseManager(Config.DATABASE_URL)
        crawler = InternetWideCrawler(db)
        
        print("✓ Crawler initialized")
        return True
    except Exception as e:
        print(f"✗ Crawler error: {e}")
        return False

def test_web_app():
    """Test web application"""
    print("\nTesting web application...")
    
    try:
        from production_app import app
        print("✓ Flask app loaded")
        print(f"✓ Routes available: {len(app.url_map._rules)} endpoints")
        return True
    except Exception as e:
        print(f"✗ Web app error: {e}")
        return False

def main():
    """Run all tests"""
    print("=" * 60)
    print("ENTERPRISE SEARCH ENGINE - Installation Test")
    print("=" * 60)
    
    results = []
    
    results.append(("Python Version", test_python_version()))
    results.append(("Required Packages", test_imports()))
    results.append(("Project Files", test_files()))
    results.append(("Database", test_database_connection()))
    results.append(("Search Engine", test_search_engine()))
    results.append(("Crawler", test_crawler()))
    results.append(("Web Application", test_web_app()))
    
    print("\n" + "=" * 60)
    print("TEST SUMMARY")
    print("=" * 60)
    
    passed = sum(1 for _, success in results if success)
    total = len(results)
    
    for test_name, success in results:
        status = "✓ PASS" if success else "✗ FAIL"
        print(f"{test_name:.<40} {status}")
    
    print("=" * 60)
    print(f"Results: {passed}/{total} tests passed")
    print("=" * 60)
    
    if passed == total:
        print("\n🎉 All tests passed! Your search engine is ready.")
        print("\nNext steps:")
        print("  1. Run: python start_search_engine.py --mode setup")
        print("  2. Run: python start_search_engine.py --mode all")
        print("  3. Open: http://localhost:5000")
        return 0
    else:
        print("\n⚠️  Some tests failed. Please fix the issues above.")
        print("\nCommon fixes:")
        print("  - Install missing packages: pip install -r requirements.txt")
        print("  - Install AI packages: pip install sentence-transformers torch")
        print("  - Check file paths and permissions")
        return 1

if __name__ == '__main__':
    sys.exit(main())
