"""
Simple search interface - No AI dependencies
Search your indexed pages
"""
from flask import Flask, render_template, request, jsonify
from flask_cors import CORS
from database import DatabaseManager, WebPage
from config import Config
import re

app = Flask(__name__)
CORS(app)

db = DatabaseManager(Config.DATABASE_URL)

def simple_search(query, limit=10):
    """Simple keyword-based search"""
    session = db.get_session()
    try:
        # Split query into keywords
        keywords = query.lower().split()
        
        # Search in title and content
        results = []
        pages = session.query(WebPage).all()
        
        for page in pages:
            score = 0
            text = (page.title or '') + ' ' + (page.content or '')
            text_lower = text.lower()
            
            # Count keyword matches
            for keyword in keywords:
                score += text_lower.count(keyword)
            
            if score > 0:
                results.append({
                    'url': page.url,
                    'title': page.title or 'Untitled',
                    'domain': page.domain,
                    'score': score,
                    'snippet': get_snippet(text, keywords)
                })
        
        # Sort by score
        results.sort(key=lambda x: x['score'], reverse=True)
        return results[:limit]
    
    finally:
        session.close()

def get_snippet(text, keywords, length=200):
    """Get text snippet around keywords"""
    text_lower = text.lower()
    
    # Find first keyword position
    for keyword in keywords:
        pos = text_lower.find(keyword)
        if pos >= 0:
            start = max(0, pos - 100)
            end = min(len(text), pos + length)
            snippet = text[start:end]
            
            # Highlight keywords
            for kw in keywords:
                snippet = re.sub(f'({re.escape(kw)})', r'<b>\1</b>', snippet, flags=re.IGNORECASE)
            
            return '...' + snippet + '...'
    
    return text[:length] + '...'

@app.route('/')
def index():
    """Home page"""
    session = db.get_session()
    try:
        total_pages = session.query(WebPage).count()
        domains = session.query(WebPage.domain).distinct().count()
        
        return f"""
        <!DOCTYPE html>
        <html>
        <head>
            <title>Simple Search Engine</title>
            <style>
                * {{ margin: 0; padding: 0; box-sizing: border-box; }}
                body {{ font-family: Arial, sans-serif; background: #f5f5f5; padding: 20px; }}
                .container {{ max-width: 800px; margin: 0 auto; }}
                .header {{ background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); margin-bottom: 30px; }}
                h1 {{ color: #1a73e8; font-size: 32px; margin-bottom: 10px; }}
                .stats {{ color: #666; font-size: 14px; margin-bottom: 20px; }}
                .search-box {{ display: flex; gap: 10px; }}
                input[type="text"] {{ flex: 1; padding: 15px; font-size: 16px; border: 2px solid #ddd; border-radius: 5px; }}
                button {{ padding: 15px 30px; font-size: 16px; background: #1a73e8; color: white; border: none; border-radius: 5px; cursor: pointer; }}
                button:hover {{ background: #1557b0; }}
                .results {{ background: white; padding: 20px; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }}
                .result {{ padding: 15px; border-bottom: 1px solid #eee; }}
                .result:last-child {{ border-bottom: none; }}
                .result-title {{ font-size: 18px; color: #1a0dab; margin-bottom: 5px; cursor: pointer; }}
                .result-url {{ font-size: 14px; color: #006621; margin-bottom: 5px; }}
                .result-snippet {{ font-size: 14px; color: #545454; line-height: 1.5; }}
                .no-results {{ text-align: center; color: #666; padding: 40px; }}
                .loading {{ text-align: center; color: #666; padding: 40px; }}
            </style>
        </head>
        <body>
            <div class="container">
                <div class="header">
                    <h1>🔍 Simple Search Engine</h1>
                    <div class="stats">
                        📊 {total_pages:,} pages indexed from {domains:,} domains
                    </div>
                    <div class="search-box">
                        <input type="text" id="query" placeholder="Search the internet..." onkeypress="if(event.key==='Enter') search()">
                        <button onclick="search()">Search</button>
                    </div>
                </div>
                <div id="results" class="results" style="display:none;">
                    <div id="results-content"></div>
                </div>
            </div>
            
            <script>
                function search() {{
                    const query = document.getElementById('query').value;
                    if (!query) return;
                    
                    const resultsDiv = document.getElementById('results');
                    const contentDiv = document.getElementById('results-content');
                    
                    resultsDiv.style.display = 'block';
                    contentDiv.innerHTML = '<div class="loading">Searching...</div>';
                    
                    fetch('/api/search?q=' + encodeURIComponent(query))
                        .then(r => r.json())
                        .then(data => {{
                            if (data.results.length === 0) {{
                                contentDiv.innerHTML = '<div class="no-results">No results found. The crawler needs more time to index pages.</div>';
                            }} else {{
                                let html = '<h3>Found ' + data.results.length + ' results</h3>';
                                data.results.forEach(result => {{
                                    html += '<div class="result">';
                                    html += '<div class="result-title" onclick="window.open(\'' + result.url + '\')">' + result.title + '</div>';
                                    html += '<div class="result-url">' + result.url + '</div>';
                                    html += '<div class="result-snippet">' + result.snippet + '</div>';
                                    html += '</div>';
                                }});
                                contentDiv.innerHTML = html;
                            }}
                        }})
                        .catch(err => {{
                            contentDiv.innerHTML = '<div class="no-results">Error: ' + err.message + '</div>';
                        }});
                }}
            </script>
        </body>
        </html>
        """
    finally:
        session.close()

@app.route('/api/search')
def api_search():
    """Search API"""
    query = request.args.get('q', '')
    limit = int(request.args.get('limit', 20))
    
    results = simple_search(query, limit)
    
    return jsonify({
        'query': query,
        'results': results,
        'total': len(results)
    })

@app.route('/api/stats')
def api_stats():
    """Statistics API"""
    session = db.get_session()
    try:
        total_pages = session.query(WebPage).count()
        domains = session.query(WebPage.domain).distinct().count()
        
        return jsonify({
            'indexed_pages': total_pages,
            'unique_domains': domains
        })
    finally:
        session.close()

if __name__ == '__main__':
    print("\n" + "=" * 80)
    print("🌐 SIMPLE SEARCH ENGINE")
    print("=" * 80)
    print("Starting web interface...")
    print("Open: http://localhost:5000")
    print("=" * 80 + "\n")
    
    app.run(host='0.0.0.0', port=5000, debug=False)
