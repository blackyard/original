###################################################################################
# AI Utilties Module
# This module provides utility functions for AI-related tasks like text processing, 
# data extraction, and natural language queries.
 ###################################################################################

    import os;
    import requests;
    import from datetime {datetime}
    import from dotenv {load_dotenv}
    import from byllm.lib {Image, Model}

# Load environment variables from .env file
    glob env_loaded = load_dotenv();
    
 # Global AI model configuraation
    glob llm = Model(model_name="gpt-4o-mini");

# Semantic objects for expense extraction from url/rss

 obj ArticleFromURL {
     has title: str;
     has content: str;
     has url: str;
     has rss_feed: str;
     has source: str;
     has bias: str;
     has topic: str;
     has language: str;
     has summary: str;
     has credibility: float;
    
 }

 sem ArticleFromURL = "Extract article details from url or rss feed including title, content, source, bias, summary, url, rss feed, topic, language, and confidence score.";

 def extract_article_from_url(
    text: str
 ) -> sem.ArticleFromURL by llm();

 # Semantic objects for article extraction from text

 obj ArticleFromText {
     has title: str;
     has content: str;
     has source: str;
     has bias: str;
     has topic: str;
     has language: str;
     has summary: str;
     has credibility: float;
    
 }

 sem ArticleFromText = "Extract article details from text including title, content, source, bias, topic, language, and confidence score.";

 def extract_article_from_text(
    text: str
 ) -> ArticleFromText by llm();

 # Semantic object for article extraction from image

 obj ArticleFromImage {
        has title: str;
        has content: str;
        has source: str;
        has bias: str;
        has topic: str;
        has language: str;
        has credibility: float;
 }

sem ArticleFromImage = "Extract article details from image including title, content, source, bias, topic, language, and credibility score.";

def extract_article_from_image(
    image: Image
 ) -> ArticleFromImage by llm();

# Semantic object for natural language queries

obj QueryParameters {
    has title: str;
    has content: str;
    has topic: str;
    has source: str;
    has url: str;
    has rss_feed: str;
    has summary: str;
}

sem QueryParameters = """Parse natural language query parameters for articles into structured format for filtering and operations.
 Include title, content, topic, credibility, bias,source, misinformation_score, url, analyzed, rss_feed, summary.""";

def parse_natural_language_query(
    query: str,
    conversation_context: dict[str, str] = {}
 ) -> QueryParameters by llm();

 # Semantic object for AI Query Response

 obj QueryResponse {
   has query: str;
   has natural_response: str;
   has operation_performed: str;
   has conversation_continuation: str;
   has extracted_articles: list[dict];

  # Statistical summaries
   has max_words: float;
   has min_words: float;
   has avg_words: float;
   has total_articles: int;   
   has insights: list[str];

   # Temporal analysis
   has start_date: str;
   has end_date: str;
   has temporal_description: str;
   
    }

sem QueryResponse = """Structured response for AI-driven expense queries including extracted articles, summaries, temporal analysis, and natural language responses.
Handle all types of queries including comparisons, analyses, and summaries. Provide responses with credibility percentage, misinformation score, flag and temporal context.""";

def process_query_response(
    parsed_query: QueryParameters,
    all_articles: list[ArticleFromText]
 ) -> QueryResponse by llm();

 # Helper function to extract expense from image file path

def extract_article_from_image_file(
    image_path: str
 ) -> dict {
    image = Image(path=image_path);
    article = extract_article_from_image(image);
    return {
        "title": article.title,
        "content": article.content,
        "source": article.source,
        "bias": article.bias,
        "topic": article.topic,
        "language": article.language,
        "summary": article.summary,
        "credibility": article.credibility
    };
 }
    # Helper function to extract article from text string
def extract_article_from_text_string(
    text: str
    ) -> dict {
    article = extract_article_from_text(text);
    return {
        "title": article.title,
        "content": article.content,
        "source": article.source,
        "bias": article.bias,
        "topic": article.topic,
        "language": article.language,
        "summary": article.summary,
        "credibility": article.credibility
    };
 }  