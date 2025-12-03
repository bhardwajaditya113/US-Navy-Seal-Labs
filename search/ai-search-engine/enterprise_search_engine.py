"""
Enterprise-Grade Search Engine - Google/Perplexity/Baidu Style
Complete implementation with all major search engine features
"""
import asyncio
import aiohttp
from typing import List, Dict, Optional, Set
from datetime import datetime, timedelta
from loguru import logger
import numpy as np
from collections import defaultdict
import hashlib
import re
from urllib.parse import urlparse, urljoin
from bs4 import BeautifulSoup

# AI/ML imports
try:
    from sentence_transformers import SentenceTransformer
    from sklearn.metrics.pairwise import cosine_similarity
    import torch
    AI_AVAILABLE = True
except ImportError:
    AI_AVAILABLE = False

from database import DatabaseManager, WebPage
from config import Config

class QueryUnderstanding:
    """Advanced query understanding and intent detection"""
    
    def __init__(self):
        self.question_words = ['what', 'how', 'why', 'when', 'where', 'who', 'which', 'whose']
        self.intent_patterns = {
            'navigational': r'\b(website|homepage|official|login|sign in)\b',
            'informational': r'\b(what|how|why|when|where|who|guide|tutorial|learn)\b',
            'transactional': r'\b(buy|purchase|order|price|shop|download|get)\b',
            'local': r'\b(near me|nearby|in [A-Z][a-z]+|location)\b'
        }
    
    def analyze_query(self, query: str) -> Dict:
        """Analyze query and extract intent, entities, and keywords"""
        query_lower = query.lower()
        
        # Detect intent
        intent = 'informational'
        for intent_type, pattern in self.intent_patterns.items():
            if re.search(pattern, query_lower):
                intent = intent_type
                break
        
        # Detect question type
        is_question = any(query_lower.startswith(q) for q in self.question_words)
        question_type = None
        if is_question:
            for q in self.question_words:
                if query_lower.startswith(q):
                    question_type = q
                    break
        
        # Extract entities (simple version)
        entities = self._extract_entities(query)
        
        # Extract keywords
        keywords = self._extract_keywords(query)
        
        return {
            'original_query': query,
            'intent': intent,
            'is_question': is_question,
            'question_type': question_type,
            'entities': entities,
            'keywords': keywords,
            'query_length': len(query.split())
        }
    
    def _extract_entities(self, query: str) -> List[str]:
        """Extract named entities from query"""
        # Simple capitalized word extraction
        words = query.split()
        entities = [w for w in words if w[0].isupper() and len(w) > 2]
        return entities
    
    def _extract_keywords(self, query: str) -> List[str]:
        """Extract important keywords from query"""
        # Remove stop words
        stop_words = {'the', 'a', 'an', 'is', 'are', 'was', 'were', 'in', 'on', 'at', 'to', 'for', 'of', 'with', 'by'}
        words = query.lower().split()
        keywords = [w for w in words if w not in stop_words and len(w) > 2]
        return keywords


class SemanticSearchEngine:
    """AI-powered semantic search with embeddings"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
        self.model = None
        self.embeddings_cache = {}
        self._initialize_model()
    
    def _initialize_model(self):
        """Initialize sentence transformer model"""
        if not AI_AVAILABLE:
            logger.warning("AI libraries not available")
            return
        
        try:
            logger.info("Loading semantic search model...")
            self.model = SentenceTransformer('all-MiniLM-L6-v2')
            logger.info("✓ Semantic search model loaded")
        except Exception as e:
            logger.error(f"Failed to load model: {e}")
    
    def encode_text(self, text: str) -> Optional[np.ndarray]:
        """Encode text to embedding vector"""
        if not self.model or not text:
            return None
        
        # Cache embeddings
        text_hash = hashlib.md5(text.encode()).hexdigest()
        if text_hash in self.embeddings_cache:
            return self.embeddings_cache[text_hash]
        
        try:
            embedding = self.model.encode(text, convert_to_numpy=True)
            self.embeddings_cache[text_hash] = embedding
            return embedding
        except Exception as e:
            logger.error(f"Encoding error: {e}")
            return None
    
    def semantic_similarity(self, text1: str, text2: str) -> float:
        """Calculate semantic similarity between two texts"""
        emb1 = self.encode_text(text1)
        emb2 = self.encode_text(text2)
        
        if emb1 is None or emb2 is None:
            return 0.0
        
        similarity = cosine_similarity(emb1.reshape(1, -1), emb2.reshape(1, -1))[0][0]
        return float(similarity)


class AdvancedRankingEngine:
    """Multi-signal ranking system (PageRank, TF-IDF, BM25, etc.)"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
        self.pagerank_scores = {}
        self.domain_authority = {}
    
    def calculate_bm25_score(self, query: str, document: str, k1: float = 1.5, b: float = 0.75) -> float:
        """Calculate BM25 score (better than TF-IDF for search)"""
        if not document:
            return 0.0
        
        query_terms = query.lower().split()
        doc_terms = document.lower().split()
        doc_len = len(doc_terms)
        
        # Average document length (simplified)
        avgdl = 500  # Assume average of 500 words
        
        score = 0.0
        for term in query_terms:
            tf = doc_terms.count(term)
            if tf == 0:
                continue
            
            # Simplified IDF (in production, calculate from corpus)
            idf = 1.0
            
            # BM25 formula
            numerator = tf * (k1 + 1)
            denominator = tf + k1 * (1 - b + b * (doc_len / avgdl))
            score += idf * (numerator / denominator)
        
        return score
    
    def calculate_freshness_score(self, crawled_at: datetime) -> float:
        """Calculate freshness score (newer = better)"""
        if not crawled_at:
            return 0.0
        
        age_days = (datetime.utcnow() - crawled_at).days
        
        # Exponential decay
        if age_days < 7:
            return 1.0
        elif age_days < 30:
            return 0.8
        elif age_days < 90:
            return 0.6
        elif age_days < 180:
            return 0.4
        elif age_days < 365:
            return 0.2
        else:
            return 0.1
    
    def calculate_domain_authority(self, domain: str) -> float:
        """Calculate domain authority score"""
        # Simplified domain authority (in production, use backlink analysis)
        known_authorities = {
            'wikipedia.org': 1.0,
            'github.com': 0.95,
            'stackoverflow.com': 0.95,
            'medium.com': 0.85,
            'reddit.com': 0.8,
        }
        
        for auth_domain, score in known_authorities.items():
            if auth_domain in domain:
                return score
        
        # Default based on domain extension
        if domain.endswith('.edu'):
            return 0.9
        elif domain.endswith('.gov'):
            return 0.95
        elif domain.endswith('.org'):
            return 0.75
        else:
            return 0.5
    
    def calculate_final_score(self, query: str, page: WebPage, semantic_sim: float = 0.0) -> float:
        """Calculate final ranking score using multiple signals"""
        weights = {
            'bm25': 0.3,
            'semantic': 0.25,
            'freshness': 0.15,
            'domain_authority': 0.15,
            'title_match': 0.10,
            'url_match': 0.05
        }
        
        score = 0.0
        
        # BM25 score
        content = (page.content or '') + ' ' + (page.title or '')
        bm25 = self.calculate_bm25_score(query, content)
        score += weights['bm25'] * min(bm25 / 10.0, 1.0)  # Normalize
        
        # Semantic similarity
        score += weights['semantic'] * semantic_sim
        
        # Freshness
        freshness = self.calculate_freshness_score(page.crawled_at)
        score += weights['freshness'] * freshness
        
        # Domain authority
        domain_auth = self.calculate_domain_authority(page.domain or '')
        score += weights['domain_authority'] * domain_auth
        
        # Title match bonus
        if page.title and query.lower() in page.title.lower():
            score += weights['title_match']
        
        # URL match bonus
        if query.lower() in page.url.lower():
            score += weights['url_match']
        
        return score


class RichSnippetGenerator:
    """Generate rich snippets and instant answers"""
    
    def generate_snippet(self, content: str, query: str, max_length: int = 200) -> str:
        """Generate snippet highlighting query terms"""
        if not content:
            return ""
        
        query_terms = query.lower().split()
        content_lower = content.lower()
        
        # Find best position (where most query terms appear together)
        best_pos = 0
        best_score = 0
        
        for i in range(0, len(content), 50):
            window = content_lower[i:i+max_length]
            score = sum(1 for term in query_terms if term in window)
            if score > best_score:
                best_score = score
                best_pos = i
        
        # Extract snippet
        snippet = content[best_pos:best_pos+max_length]
        
        # Clean up
        if best_pos > 0:
            snippet = "..." + snippet
        if best_pos + max_length < len(content):
            snippet = snippet + "..."
        
        return snippet.strip()
    
    def generate_instant_answer(self, query: str, top_page: WebPage) -> Optional[Dict]:
        """Generate instant answer for questions"""
        if not top_page or not top_page.content:
            return None
        
        query_lower = query.lower()
        
        # Check if it's a definition question
        if any(q in query_lower for q in ['what is', 'define', 'meaning of']):
            # Extract first paragraph or sentence
            content = top_page.content[:500]
            sentences = re.split(r'[.!?]+', content)
            if sentences:
                answer = sentences[0].strip()
                return {
                    'type': 'definition',
                    'answer': answer,
                    'source': top_page.url,
                    'title': top_page.title
                }
        
        return None


class EnterpriseSearchEngine:
    """Main enterprise search engine combining all features"""
    
    def __init__(self, db_manager: DatabaseManager):
        self.db = db_manager
        self.query_understanding = QueryUnderstanding()
        self.semantic_engine = SemanticSearchEngine(db_manager)
        self.ranking_engine = AdvancedRankingEngine(db_manager)
        self.snippet_generator = RichSnippetGenerator()
        
        # Statistics
        self.search_count = 0
        self.cache = {}
    
    async def search(
        self,
        query: str,
        limit: int = 10,
        offset: int = 0,
        filters: Optional[Dict] = None
    ) -> Dict:
        """
        Perform comprehensive search with all features
        
        Args:
            query: Search query
            limit: Number of results
            offset: Pagination offset
            filters: Optional filters (date, domain, type)
        
        Returns:
            Complete search results with metadata
        """
        self.search_count += 1
        start_time = datetime.utcnow()
        
        # Analyze query
        query_analysis = self.query_understanding.analyze_query(query)
        logger.info(f"Query analysis: intent={query_analysis['intent']}, "
                   f"is_question={query_analysis['is_question']}")
        
        # Get results from database
        session = self.db.get_session()
        try:
            # Build query
            db_query = session.query(WebPage)
            
            # Apply keyword filters
            keywords = query_analysis['keywords']
            if keywords:
                from sqlalchemy import or_, and_
                conditions = []
                for keyword in keywords:
                    conditions.append(
                        or_(
                            WebPage.title.ilike(f'%{keyword}%'),
                            WebPage.content.ilike(f'%{keyword}%'),
                            WebPage.url.ilike(f'%{keyword}%')
                        )
                    )
                db_query = db_query.filter(or_(*conditions))
            
            # Apply filters
            if filters:
                if 'domain' in filters:
                    db_query = db_query.filter(WebPage.domain.ilike(f"%{filters['domain']}%"))
                
                if 'date_range' in filters:
                    if filters['date_range'] == 'week':
                        cutoff = datetime.utcnow() - timedelta(days=7)
                        db_query = db_query.filter(WebPage.crawled_at >= cutoff)
                    elif filters['date_range'] == 'month':
                        cutoff = datetime.utcnow() - timedelta(days=30)
                        db_query = db_query.filter(WebPage.crawled_at >= cutoff)
                    elif filters['date_range'] == 'year':
                        cutoff = datetime.utcnow() - timedelta(days=365)
                        db_query = db_query.filter(WebPage.crawled_at >= cutoff)
            
            # Get pages
            pages = db_query.limit(limit * 10).all()  # Get more for reranking
            
            if not pages:
                return {
                    'query': query,
                    'query_analysis': query_analysis,
                    'total': 0,
                    'results': [],
                    'instant_answer': None,
                    'related_searches': [],
                    'search_time_ms': 0
                }
            
            # Calculate semantic similarity if available
            query_embedding = self.semantic_engine.encode_text(query)
            
            # Score and rank all pages
            scored_pages = []
            for page in pages:
                semantic_sim = 0.0
                if query_embedding is not None:
                    page_text = f"{page.title or ''} {(page.content or '')[:1000]}"
                    page_embedding = self.semantic_engine.encode_text(page_text)
                    if page_embedding is not None:
                        semantic_sim = float(cosine_similarity(
                            query_embedding.reshape(1, -1),
                            page_embedding.reshape(1, -1)
                        )[0][0])
                
                final_score = self.ranking_engine.calculate_final_score(
                    query, page, semantic_sim
                )
                
                scored_pages.append({
                    'page': page,
                    'score': final_score,
                    'semantic_similarity': semantic_sim
                })
            
            # Sort by score
            scored_pages.sort(key=lambda x: x['score'], reverse=True)
            
            # Pagination
            result_pages = scored_pages[offset:offset+limit]
            
            # Format results
            results = []
            for item in result_pages:
                page = item['page']
                snippet = self.snippet_generator.generate_snippet(
                    page.content or '', query
                )
                
                results.append({
                    'url': page.url,
                    'title': page.title or 'No title',
                    'snippet': snippet,
                    'domain': page.domain,
                    'score': round(item['score'], 4),
                    'semantic_similarity': round(item['semantic_similarity'], 4),
                    'crawled_at': page.crawled_at.isoformat() if page.crawled_at else None,
                    'content_type': page.content_type,
                    'freshness': 'recent' if (datetime.utcnow() - page.crawled_at).days < 7 else 'older'
                })
            
            # Generate instant answer for questions
            instant_answer = None
            if query_analysis['is_question'] and scored_pages:
                instant_answer = self.snippet_generator.generate_instant_answer(
                    query, scored_pages[0]['page']
                )
            
            # Generate related searches
            related_searches = self._generate_related_searches(query, query_analysis)
            
            # Calculate search time
            search_time = int((datetime.utcnow() - start_time).total_seconds() * 1000)
            
            return {
                'query': query,
                'query_analysis': query_analysis,
                'total': len(scored_pages),
                'showing': len(results),
                'offset': offset,
                'limit': limit,
                'results': results,
                'instant_answer': instant_answer,
                'related_searches': related_searches,
                'search_time_ms': search_time,
                'features': {
                    'semantic_search': query_embedding is not None,
                    'ai_ranking': True,
                    'instant_answers': instant_answer is not None
                }
            }
        
        finally:
            session.close()
    
    def _generate_related_searches(self, query: str, analysis: Dict) -> List[str]:
        """Generate related search suggestions"""
        related = []
        
        # Add question variations
        if not analysis['is_question']:
            related.extend([
                f"what is {query}",
                f"how to {query}",
                f"{query} explained"
            ])
        
        # Add comparison queries
        if analysis['query_length'] <= 2:
            related.extend([
                f"{query} vs",
                f"best {query}",
                f"{query} review"
            ])
        
        # Add related topics
        keywords = analysis['keywords']
        if len(keywords) > 1:
            for i in range(min(len(keywords), 3)):
                related.append(f"{keywords[i]} tutorial")
        
        return related[:8]
    
    def get_autocomplete_suggestions(self, partial_query: str, limit: int = 5) -> List[str]:
        """Get autocomplete suggestions"""
        if len(partial_query) < 2:
            return []
        
        session = self.db.get_session()
        try:
            # Find titles matching the partial query
            suggestions = session.query(WebPage.title).filter(
                WebPage.title.ilike(f'%{partial_query}%'),
                WebPage.title.isnot(None)
            ).distinct().limit(limit * 2).all()
            
            result = []
            for title, in suggestions:
                if title and partial_query.lower() in title.lower():
                    # Extract relevant portion
                    result.append(title[:60])
                    if len(result) >= limit:
                        break
            
            # Add common completions
            common = [
                f"{partial_query} meaning",
                f"{partial_query} tutorial",
                f"what is {partial_query}"
            ]
            
            for c in common:
                if len(result) >= limit:
                    break
                if c not in result:
                    result.append(c)
            
            return result[:limit]
        
        finally:
            session.close()
    
    def get_statistics(self) -> Dict:
        """Get search engine statistics"""
        session = self.db.get_session()
        try:
            total_pages = session.query(WebPage).count()
            total_domains = session.query(WebPage.domain).distinct().count()
            recent_pages = session.query(WebPage).filter(
                WebPage.crawled_at >= datetime.utcnow() - timedelta(days=7)
            ).count()
            
            return {
                'total_pages_indexed': total_pages,
                'total_domains': total_domains,
                'recent_crawls_7days': recent_pages,
                'total_searches': self.search_count,
                'ai_features_enabled': self.semantic_engine.model is not None
            }
        
        finally:
            session.close()


# Example usage
if __name__ == "__main__":
    from config import Config
    
    # Initialize
    db = DatabaseManager(Config.DATABASE_URL)
    search_engine = EnterpriseSearchEngine(db)
    
    # Example search
    async def test_search():
        results = await search_engine.search(
            query="what is machine learning",
            limit=10,
            filters={'date_range': 'month'}
        )
        
        print(f"Query: {results['query']}")
        print(f"Intent: {results['query_analysis']['intent']}")
        print(f"Total results: {results['total']}")
        print(f"Search time: {results['search_time_ms']}ms")
        print(f"\nResults:")
        for i, result in enumerate(results['results'], 1):
            print(f"{i}. {result['title']}")
            print(f"   {result['url']}")
            print(f"   Score: {result['score']}")
            print()
    
    asyncio.run(test_search())
