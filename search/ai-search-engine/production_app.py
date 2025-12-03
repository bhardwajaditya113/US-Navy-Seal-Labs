"""
Modern Web Interface - Google/Perplexity Style
Production-ready Flask application with all search features
"""
from flask import Flask, render_template, request, jsonify
from flask_cors import CORS
import asyncio
from datetime import datetime
from loguru import logger
import os

from database import DatabaseManager
from enterprise_search_engine import EnterpriseSearchEngine
from internet_wide_crawler import InternetWideCrawler
from config import Config

# Initialize Flask app
app = Flask(__name__)
CORS(app)

# Initialize components
db = DatabaseManager(Config.DATABASE_URL)
search_engine = EnterpriseSearchEngine(db)
crawler = InternetWideCrawler(db)

# Global statistics
stats = {
    'total_searches': 0,
    'server_start_time': datetime.utcnow()
}


@app.route('/')
def index():
    """Main search page"""
    return render_template('search.html')


@app.route('/api/search', methods=['GET'])
async def api_search():
    """
    Search API endpoint
    
    Query parameters:
        q: Search query (required)
        limit: Number of results (default: 10)
        offset: Pagination offset (default: 0)
        date_range: Filter by date (week, month, year)
        domain: Filter by domain
    """
    query = request.args.get('q', '').strip()
    
    if not query:
        return jsonify({'error': 'Query parameter "q" is required'}), 400
    
    # Parse parameters
    limit = min(int(request.args.get('limit', 10)), 100)
    offset = int(request.args.get('offset', 0))
    
    # Filters
    filters = {}
    if request.args.get('date_range'):
        filters['date_range'] = request.args.get('date_range')
    if request.args.get('domain'):
        filters['domain'] = request.args.get('domain')
    
    try:
        # Perform search
        results = await search_engine.search(
            query=query,
            limit=limit,
            offset=offset,
            filters=filters if filters else None
        )
        
        stats['total_searches'] += 1
        
        return jsonify(results)
    
    except Exception as e:
        logger.error(f"Search error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/autocomplete', methods=['GET'])
def api_autocomplete():
    """
    Autocomplete API endpoint
    
    Query parameters:
        q: Partial query (required)
        limit: Number of suggestions (default: 5)
    """
    query = request.args.get('q', '').strip()
    
    if not query or len(query) < 2:
        return jsonify({'suggestions': []})
    
    limit = min(int(request.args.get('limit', 5)), 10)
    
    try:
        suggestions = search_engine.get_autocomplete_suggestions(query, limit)
        return jsonify({'suggestions': suggestions})
    
    except Exception as e:
        logger.error(f"Autocomplete error: {e}")
        return jsonify({'suggestions': []})


@app.route('/api/stats', methods=['GET'])
def api_stats():
    """Get search engine statistics"""
    try:
        engine_stats = search_engine.get_statistics()
        crawler_stats = crawler.get_statistics()
        
        uptime = (datetime.utcnow() - stats['server_start_time']).total_seconds()
        
        return jsonify({
            'engine': engine_stats,
            'crawler': crawler_stats,
            'server': {
                'total_api_searches': stats['total_searches'],
                'uptime_seconds': int(uptime),
                'start_time': stats['server_start_time'].isoformat()
            }
        })
    
    except Exception as e:
        logger.error(f"Stats error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/crawler/start', methods=['POST'])
async def api_crawler_start():
    """Start crawler (admin endpoint)"""
    try:
        max_pages = int(request.json.get('max_pages', 1000))
        
        # Start crawler in background
        asyncio.create_task(crawler.crawl_continuously(max_pages))
        
        return jsonify({
            'status': 'started',
            'max_pages': max_pages
        })
    
    except Exception as e:
        logger.error(f"Crawler start error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/api/crawler/stats', methods=['GET'])
def api_crawler_stats():
    """Get crawler statistics"""
    try:
        stats = crawler.get_statistics()
        return jsonify(stats)
    
    except Exception as e:
        logger.error(f"Crawler stats error: {e}")
        return jsonify({'error': str(e)}), 500


@app.route('/health', methods=['GET'])
def health():
    """Health check endpoint"""
    return jsonify({
        'status': 'healthy',
        'timestamp': datetime.utcnow().isoformat(),
        'version': '1.0.0'
    })


@app.errorhandler(404)
def not_found(error):
    """404 handler"""
    return jsonify({'error': 'Endpoint not found'}), 404


@app.errorhandler(500)
def internal_error(error):
    """500 handler"""
    logger.error(f"Internal error: {error}")
    return jsonify({'error': 'Internal server error'}), 500


def run_server(host='0.0.0.0', port=5000, debug=False):
    """Run the Flask server"""
    logger.info(f"Starting search engine server on {host}:{port}")
    logger.info(f"AI features enabled: {search_engine.semantic_engine.model is not None}")
    
    app.run(host=host, port=port, debug=debug)


if __name__ == '__main__':
    # Ensure database is initialized
    db.create_tables()
    
    # Run server
    run_server(debug=True)
