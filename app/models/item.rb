class Item < ApplicationRecord
  # Scopes

  # Constants

  # Callbacks

  # Attr_accessors

  # Associations
  has_many :quote_items

  # Enums

  # Validations
  validates :name, presence: true
  validates :name, uniqueness: { case_sensitive: false }

  # Delegations

  # Methods
end
