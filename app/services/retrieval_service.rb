class RetrievalService
  STOPWORDS = %w[
    a an and are as at be but by for if in into is it no not of on or such that the their then there these they this to was will with
  ].freeze

  def initialize(query)
    @query = query
    @cleaned_query = normalize_text(query)
  end

  def perform
    # Keyword extraction: unique, no stopwords, length > 2
    keywords = @cleaned_query.split(/\s+/)
                             .uniq
                             .reject { |w| STOPWORDS.include?(w) || w.length <= 2 }
    
    return [] if keywords.empty?

    scored_chunks = Chunk.all.map do |chunk|
      score = calculate_complex_score(chunk, keywords)
      { chunk: chunk, score: score }
    end

    # Sort and return top 3
    scored_chunks.select { |c| c[:score] > 0 }
                 .sort_by { |c| -c[:score] }
                 .take(3)
  end

  private

  def normalize_text(text)
    text.downcase
        .gsub("-", " ")
        .gsub(/[^\w\s]/, "")
        .gsub(/\s+/, " ")
        .strip
  end

  def calculate_complex_score(chunk, keywords)
    content = chunk.cleaned_content
    words = content.split(/\s+/)
    word_count = chunk.word_count || words.length
    
    score = 0.0

    # 1. Frequency & Importance Score
    keywords.each do |kw|
      count = words.count(kw)
      if count > 0
        # Frequency component
        score += count
        
        # Importance component (longer words = higher weight)
        score += (kw.length * 0.1)
      end

      # 2. Partial Match (e.g. "learn" matches "learning")
      # Only if not already matched exactly to avoid double counting
      if count == 0 && content.include?(kw)
        score += 0.5
      end
    end

    # 3. Phrase Matching (Strong Boost)
    # Check if the full normalized query appearing as a phrase
    if content.include?(@cleaned_query)
      score += 10.0
    end

    # 4. Positional Boost
    # Earlier chunks in a document get a slight boost
    score += (1.0 / (chunk.chunk_index + 1))

    # 5. Length Normalization
    # Prevent long chunks from dominating by normalizing by sqrt of length
    normalized_score = score / Math.sqrt([word_count, 1].max)

    normalized_score
  end
end
