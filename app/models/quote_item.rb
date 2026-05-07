class QuoteItem < ApplicationRecord
  VAT_RATES = [ 0.0, 5.5, 10.0, 20.0 ].freeze

  belongs_to :quote
  belongs_to :item

  validates :quantity, presence: true, numericality: { greater_than: 0, only_integer: true }
  validates :unit_price, presence: true, numericality: { greater_than: 0 }
  validates :vat_rate, inclusion: { in: VAT_RATES }

  def total_ht
    quantity * unit_price
  end

  def total_tva
    total_ht * vat_rate / 100
  end

  def total_ttc
    total_ht + total_tva
  end
end
