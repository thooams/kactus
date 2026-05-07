class Quote < ApplicationRecord
  # Scopes
  scope :recent, -> { order(created_at: :desc) }

  # Constants

  # Callbacks
  before_destroy :prevent_destroy_if_locked

  # Attr_accessors

  # Associations
  has_many :quote_items, dependent: :destroy
  has_many :items, through: :quote_items

  # Enums

  # Validations
  validates :name, presence: true

  # Delegations

  # Methods
  def locked?
    locked_at.present?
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

  private

  def prevent_destroy_if_locked
    throw(:abort) if locked?
  end
end
