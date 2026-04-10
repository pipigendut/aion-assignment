require 'pdf-reader'

class IngestionService
  def initialize(file, title: nil)
    @file = file
    @title = title || (file.respond_to?(:original_filename) ? file.original_filename : "Untitled Document")
  end

  def perform
    text = extract_text
    return false if text.blank?

    document = Document.create!(title: @title, source: @title)
    
    chunks_data = ChunkingService.new(text).perform
    
    chunks_data.each_with_index do |chunk_attr, index|
      document.chunks.create!(
        content: chunk_attr[:content],
        cleaned_content: chunk_attr[:cleaned_content],
        chunk_index: index,
        word_count: chunk_attr[:word_count]
      )
    end

    document
  end

  private

  def extract_text
    extension = File.extname(@file.path).downcase
    
    case extension
    when '.pdf'
      extract_from_pdf
    when '.txt'
      File.read(@file.path)
    else
      # If it's an ActionDispatch::Http::UploadedFile, it might not have the extension in the path
      # but in original_filename
      if @file.respond_to?(:original_filename)
        ext = File.extname(@file.original_filename).downcase
        return extract_from_pdf if ext == '.pdf'
        return File.read(@file.path) if ext == '.txt'
      end
      
      File.read(@file.path) # Fallback to text
    end
  rescue StandardError => e
    Rails.logger.error("Text extraction failed: #{e.message}")
    nil
  end

  def extract_from_pdf
    reader = PDF::Reader.new(@file.path)
    reader.pages.map(&:text).join("\n")
  end
end
