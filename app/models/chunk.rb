class Chunk < ApplicationRecord
  belongs_to :document

  def score_label(score)
    "Relevance Score: #{score}"
  end
end
