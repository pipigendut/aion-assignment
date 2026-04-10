class ChunkingService
  DEFAULT_CHUNK_SIZE = 150
  DEFAULT_OVERLAP = 20

  def initialize(text, chunk_size: DEFAULT_CHUNK_SIZE, overlap: DEFAULT_OVERLAP)
    @text = text
    @chunk_size = chunk_size
    @overlap = overlap
  end

  def perform
    words = @text.split(/\s+/)
    chunks = []
    
    start_index = 0
    while start_index < words.length
      end_index = [start_index + @chunk_size, words.length].min
      chunk_words = words[start_index...end_index]
      
      content = chunk_words.join(" ")
      cleaned_content = normalize_text(content)
      
      chunks << {
        content: content,
        cleaned_content: cleaned_content,
        word_count: chunk_words.length
      }
      
      # Move forward by chunk_size - overlap
      start_index += (@chunk_size - @overlap)
      
      # Break if we've reached the end and standard increment would go beyond
      break if start_index >= words.length || chunk_words.length < @chunk_size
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
