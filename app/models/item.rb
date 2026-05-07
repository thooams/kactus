class Item < ApplicationRecord
  has_many :quote_items

  validates :name, presence: true
  validates :name, uniqueness: { case_sensitive: false }
end
