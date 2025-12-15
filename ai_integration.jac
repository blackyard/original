# AI Integration Utilities
import from dotenv {load_dotenv}
import from byllm.lib { Model }
import from datetime { date, timedelta, datetime }

glob env_loaded = load_dotenv();
    
glob llm = Model(model_name="groq/llama-3.3-70b-versatile", verbose=False);


# Comprehensive article extraction from URL
obj ArticleFromURL {
    has title: str;
    has source_url: str;
    has bias_category: str;
    has topic: str;
    has language: str;
    has summary: str;
    has credibility_score: float;
   
}

sem ArticleFromURL.title="extract article title from url";
sem ArticleFromURL.source_url="extract original source url";
sem ArticleFromURL.bias_category="determine political/ideological bias category";
sem ArticleFromURL.topic="identify primary topic or category";
sem ArticleFromURL.language="detect primary language and return ISO code";
sem ArticleFromURL.summary="provide concise 2-3 sentence summary";
sem ArticleFromURL.credibility_score="evaluate credibility score from 0.0-1.0";

"""You are a article analysis assistant for the News Curator Website. Your task is to extract comprehensive article details from the provided URL text with full context and provide insights on the article title, source url, bias category, topic, language, summary, and credibility score."""
def analyzing(feedback: str) -> ArticleFromURL by llm();

""""You are an intelligent automated news curator bot for the website. Your task is to generate a natural, context-aware and kind reply based on the feedback, title, source_url, bias_category, topic, language, summary, and credibility_score. 
Evaluate credibility on scale 0.0-1.0 based on: source citations, factual claims, writing quality, logical consistency, and evidence quality. Return only the numeric score. 
Identify specific red flags or concerns: unverified claims, misleading statistics, biased framing, missing context, logical fallacies, emotional manipulation. Return as list of alert strings. 
Provide a comprehensive 3-4 sentence summary that captures the main points, context, and key arguments of the article. Extract 5-10 most relevant keywords and key phrases that capture the article's main topics and themes. 
Assess misinformation risk on scale 0.0-1.0 based on: false claims, misleading framing, lack of sources, logical fallacies, and emotional manipulation. Return only the numeric score.
Detect the primary language and return ISO language code (e.g., 'en', 'es', 'fr'). Generate a clear, accurate headline that captures the main point of the article in 8-12 words. 
Avoid robotic or unnatural phrasing. Make it sound like a human wrote it, not robotic or overly structured."""
def response_generator(feedback: str,title: str, source_url: str, bias_category: str, topic: str, language: str, summary: str, credibility_score: float) -> str by llm();


def validate_credibility_score(score: float) -> float {
    
    if score < 0.0 {
        return 0.0;
    }
    if score > 1.0 {
        return 1.0;
    }
    return score;
}

def format_bias_category(bias: str) -> str {
   
    bias_lower = bias.lower().strip();
    valid_categories = ["factual", "balanced", "subjective influence", "unbalanced", "unfair", "misleading", "false", "unknown"];
    
    if bias_lower in valid_categories {
        return bias_lower;
    }
    return bias;
}
