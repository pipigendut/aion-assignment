class ChunkingService
  DEFAULT_CHUNK_SIZE = 150
  DEFAULT_OVERLAP = 20

  def initialize(text, chunk_size: DEFAULT_CHUNK_SIZE, overlap: DEFAULT_OVERLAP)
    @text = text
    @chunk_size = chunk_size
    @overlap = overlap
  end

  def perform
    # Find positions of all words (non-whitespace segments) to maintain structure
    word_indices = []
    @text.scan(/\S+/) do
      word_indices << { 
        start: Regexp.last_match.begin(0), 
        end: Regexp.last_match.end(0) 
      }
    end

    return [] if word_indices.empty?

    chunks = []
    start_idx = 0

    while start_idx < word_indices.length
      # Find the end boundary for this chunk
      end_idx = [start_idx + @chunk_size, word_indices.length].min
      
      # Slice the original text from start of first word to end of last word
      # this preserves all whitespace (newlines, tabs, multiple spaces) in between
      char_start = word_indices[start_idx][:start]
      char_end = word_indices[end_idx - 1][:end]
      
      content = @text[char_start...char_end].to_s
      cleaned_content = normalize_text(content)
      
      chunks << {
        content: content,
        cleaned_content: cleaned_content,
        word_count: end_idx - start_idx
      }
      
      # Move forward by chunk_size - overlap
      start_idx += (@chunk_size - @overlap)
      
      # Prevent infinite loops and stop if we've reached the end
      break if start_idx >= word_indices.length || end_idx == word_indices.length
    end
    
    chunks
  end

  private

  def normalize_text(text)
    # 1. Lowercase
    # 2. Replace hyphens with spaces (e.g., e-learning -> e learning)
    # 3. Remove punctuation
    # 4. Collapse whitespace
    text.downcase
        .gsub("-", " ")
        .gsub(/[^\w\s]/, "")
        .gsub(/\s+/, " ")
        .strip
  end
end
