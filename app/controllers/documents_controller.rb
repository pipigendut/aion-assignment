class DocumentsController < ApplicationController
  def create
    file = params[:file]
    
    if file.blank?
      render json: { error: "No file provided" }, status: :unprocessable_entity
      return
    end

    service = IngestionService.new(file)
    document = service.perform

    if document
      render json: {
        message: "Document uploaded and ingested successfully",
        document: {
          id: document.id,
          title: document.title,
          chunk_count: document.chunks.count
        }
      }, status: :created
    else
      render json: { error: "Failed to ingest document" }, status: :unprocessable_entity
    end
  rescue StandardError => e
    render json: { error: e.message }, status: :internal_server_error
  end

  def index
    documents = Document.all.map do |doc|
      {
        id: doc.id,
        title: doc.title,
        source: doc.source,
        chunk_count: doc.chunks.count,
        created_at: doc.created_at
      }
    end
    render json: documents
  end

  def destroy
    document = Document.find(params[:id])
    document.destroy
    render json: { message: "Document deleted" }
  end
end
