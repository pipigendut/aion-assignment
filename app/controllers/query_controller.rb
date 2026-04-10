class QueryController < ApplicationController
  def ask
    query = params[:query]

    if query.blank?
      render json: { error: "Query cannot be empty" }, status: :unprocessable_entity
      return
    end

    # 1. Retrieve relevant chunks
    retrieval_service = RetrievalService.new(query)
    retrieved_chunks = retrieval_service.perform

    # 2. Build answer from chunks
    answer_builder = AnswerBuilder.new(query, retrieved_chunks)
    result = answer_builder.perform

    render json: {
      query: query,
      answer: result[:answer],
      sources: result[:sources]
    }
  rescue StandardError => e
    render json: { error: e.message }, status: :internal_server_error
  end
end
