class AnswerBuilder
  def initialize(query, retrieval_results)
    @query = query
    @retrieval_results = retrieval_results # Array of { chunk: chunk, score: score }
  end

  def perform
    if @retrieval_results.empty?
      return {
        answer: "I'm sorry, I couldn't find any relevant information to answer your question.",
        sources: []
      }
    end

    # Merge top chunks into a single readable paragraph
    # We join them with a simple space, but could also attempt sentence-aware merging
    combined_content = @retrieval_results.map { |r| r[:chunk].content.strip }.join(" ")
    
    # Optionally highlight keywords (keeping it as per previous implementation but applying to combined)
    highlighted_content = highlight_keywords(combined_content)
    
    sources = @retrieval_results.map do |r|
      {
        document: r[:chunk].document.title,
        chunk_index: r[:chunk].chunk_index
      }
    end

    {
      answer: highlighted_content,
      sources: sources
    }
  end

  private

  def highlight_keywords(text)
    # Extracts keywords from query (non-stopwords)
    keywords = @query.downcase.gsub(/[^\w\s]/, "").split(/\s+/).reject do |kw|
      RetrievalService::STOPWORDS.include?(kw)
    end

    # Wrap each keyword in ** (markdown bold)
    highlighted = text
    keywords.each do |kw|
      # Case insensitive matching, word boundary
      highlighted = highlighted.gsub(/\b(#{Regexp.escape(kw)})\b/i, '**\1**')
    end
    
    highlighted
  end
end
