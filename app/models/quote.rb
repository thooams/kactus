class Quote < ApplicationRecord
  has_many :quote_items, dependent: :destroy
  has_many :items, through: :quote_items

  validates :name, presence: true

  scope :recent, -> { order(created_at: :desc) }

  def locked?
    locked_at.present?
  end

  def status_label
    locked? ? "Validé" : "En cours d'édition"
  end

  def total_ht
    quote_items.sum(&:total_ht)
  end

  def total_tva
    quote_items.sum(&:total_tva)
  end

  def total_ttc
    quote_items.sum(&:total_ttc)
  end
end
