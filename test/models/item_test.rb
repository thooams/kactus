require "test_helper"

class ItemTest < ActiveSupport::TestCase
  test "name presence validation" do
    item = Item.new(name: "")
    assert_not item.valid?
    assert_includes item.errors[:name], "can't be blank"
  end

  test "name uniqueness is case-insensitive" do
    existing = items(:one)
    duplicate = Item.new(name: existing.name.upcase)
    assert_not duplicate.valid?
    assert_includes duplicate.errors[:name], "has already been taken"
  end

  test "has many quote_items association" do
    item = items(:one)
    quote = Quote.create!(name: "Test Quote")
    QuoteItem.create!(quote: quote, item: item, quantity: 1, unit_price: 10.0, vat_rate: 20.0)
    assert_equal 1, item.quote_items.count
  end
end
