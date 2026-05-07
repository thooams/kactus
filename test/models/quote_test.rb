require "test_helper"

class QuoteTest < ActiveSupport::TestCase
  def setup
    @item = items(:one)
  end

  test "name presence validation" do
    quote = Quote.new(name: "")
    assert_not quote.valid?
    assert_includes quote.errors[:name], "can't be blank"
  end

  test "locked? returns false when locked_at is nil" do
    quote = Quote.new(name: "Draft", locked_at: nil)
    assert_not quote.locked?
  end

  test "locked? returns true when locked_at is set" do
    quote = Quote.new(name: "Validated", locked_at: Time.current)
    assert quote.locked?
  end

  test "cascade destroy removes associated quote_items" do
    quote = Quote.create!(name: "Quote with items")
    QuoteItem.create!(quote: quote, item: @item, quantity: 1, unit_price: 10.0, vat_rate: 20.0)
    item2 = Item.create!(name: "Another Item")
    QuoteItem.create!(quote: quote, item: item2, quantity: 2, unit_price: 50.0, vat_rate: 5.5)

    assert_difference "QuoteItem.count", -2 do
      quote.destroy
    end
  end

  test "total_ht aggregates correctly across items" do
    quote = Quote.create!(name: "Aggregate Quote")
    QuoteItem.create!(quote: quote, item: @item, quantity: 2, unit_price: 100.0, vat_rate: 20.0)
    item2 = Item.create!(name: "Item B")
    QuoteItem.create!(quote: quote, item: item2, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    assert_equal 250.0, quote.total_ht
  end

  test "total_tva aggregates correctly across items" do
    quote = Quote.create!(name: "TVA Quote")
    QuoteItem.create!(quote: quote, item: @item, quantity: 2, unit_price: 100.0, vat_rate: 20.0)
    item2 = Item.create!(name: "Item C")
    QuoteItem.create!(quote: quote, item: item2, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    assert_equal 45.0, quote.total_tva
  end

  test "total_ttc aggregates correctly across items" do
    quote = Quote.create!(name: "TTC Quote")
    QuoteItem.create!(quote: quote, item: @item, quantity: 2, unit_price: 100.0, vat_rate: 20.0)
    item2 = Item.create!(name: "Item D")
    QuoteItem.create!(quote: quote, item: item2, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    assert_equal 295.0, quote.total_ttc
  end

  test "recent scope returns most recent first" do
    older = Quote.create!(name: "Older", created_at: 2.years.ago)
    newer = Quote.create!(name: "Newer", created_at: 1.year.ago)
    recent_ids = Quote.recent.pluck(:id)
    assert recent_ids.index(newer.id) < recent_ids.index(older.id),
      "Expected 'Newer' (#{newer.id}) to appear before 'Older' (#{older.id}) in recent scope"
  end
end
