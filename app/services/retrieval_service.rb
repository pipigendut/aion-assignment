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
    
    match_score = 0.0

    # 1. Frequency & Importance Score
    keywords.each do |kw|
      count = words.count(kw)
      if count > 0
        # Frequency component
        match_score += count
        
        # Importance component (longer words = higher weight)
        match_score += (kw.length * 0.1)
      end

      # 2. Partial Match
      if count == 0 && content.include?(kw)
        match_score += 0.5
      end
    end

    # 3. Phrase Matching (Strong Boost)
    if content.include?(@cleaned_query)
      match_score += 10.0
    end

    # CRITICAL: If no keywords or phrases matched, the score must be 0
    # This prevents irrelevant the first chunks of documents from appearing by default
    return 0.0 if match_score == 0.0

    # 4. Positional Boost (Applied only if we have a match)
    # Earlier chunks get a slight boost
    match_score += (1.0 / (chunk.chunk_index + 1))

    # 5. Length Normalization
    normalized_score = match_score / Math.sqrt([word_count, 1].max)

    normalized_score
  end
end
