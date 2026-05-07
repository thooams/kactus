require "test_helper"

class QuoteItemTest < ActiveSupport::TestCase
  def setup
    @quote = quotes(:one)
    @item = items(:one)
  end

  test "belongs_to quote is required" do
    qi = QuoteItem.new(item: @item, quantity: 1, unit_price: 10.0, vat_rate: 20.0)
    assert_not qi.valid?
    assert_includes qi.errors[:quote], "must exist"
  end

  test "belongs_to item is required" do
    qi = QuoteItem.new(quote: @quote, quantity: 1, unit_price: 10.0, vat_rate: 20.0)
    assert_not qi.valid?
    assert_includes qi.errors[:item], "must exist"
  end

  test "quantity presence" do
    qi = QuoteItem.new(quote: @quote, item: @item, quantity: nil, unit_price: 10.0, vat_rate: 20.0)
    assert_not qi.valid?
    assert_includes qi.errors[:quantity], "can't be blank"
  end

  test "quantity must be integer greater than 0" do
    [ 0, -1 ].each do |val|
      qi = QuoteItem.new(quote: @quote, item: @item, quantity: val, unit_price: 10.0, vat_rate: 20.0)
      assert_not qi.valid?, "Expected #{val} to be invalid"
    end

    qi_fraction = QuoteItem.new(quote: @quote, item: @item, quantity: 1.5, unit_price: 10.0, vat_rate: 20.0)
    assert_not qi_fraction.valid?
  end

  test "unit_price presence" do
    qi = QuoteItem.new(quote: @quote, item: @item, quantity: 1, unit_price: nil, vat_rate: 20.0)
    assert_not qi.valid?
    assert_includes qi.errors[:unit_price], "can't be blank"
  end

  test "unit_price must be greater than 0" do
    [ 0, -5.0 ].each do |val|
      qi = QuoteItem.new(quote: @quote, item: @item, quantity: 1, unit_price: val, vat_rate: 20.0)
      assert_not qi.valid?, "Expected #{val} to be invalid"
    end
  end

  test "vat_rate must be in allowed values" do
    [ 0.0, 5.5, 10.0, 20.0 ].each do |rate|
      qi = QuoteItem.new(quote: @quote, item: @item, quantity: 1, unit_price: 10.0, vat_rate: rate)
      assert qi.valid?, "Expected #{rate} to be valid"
    end

    qi_invalid = QuoteItem.new(quote: @quote, item: @item, quantity: 1, unit_price: 10.0, vat_rate: 15.0)
    assert_not qi_invalid.valid?
    assert_includes qi_invalid.errors[:vat_rate], "is not included in the list"
  end

  test "total_ht equals quantity times unit_price" do
    qi = QuoteItem.new(quantity: 3, unit_price: 100.0, vat_rate: 20.0)
    assert_equal 300.0, qi.total_ht
  end

  test "total_tva equals total_ht times vat_rate divided by 100" do
    qi = QuoteItem.new(quantity: 3, unit_price: 100.0, vat_rate: 20.0)
    assert_equal 60.0, qi.total_tva
  end

  test "total_ttc equals total_ht plus total_tva" do
    qi = QuoteItem.new(quantity: 3, unit_price: 100.0, vat_rate: 20.0)
    assert_equal 360.0, qi.total_ttc
  end

  test "vat_rate 0.0 means ttc equals ht" do
    qi = QuoteItem.new(quantity: 2, unit_price: 50.0, vat_rate: 0.0)
    assert_equal qi.total_ht, qi.total_ttc
    assert_equal 0, qi.total_tva
  end

  test "known values: qty=3 price=100 vat=20" do
    qi = QuoteItem.new(quantity: 3, unit_price: 100.0, vat_rate: 20.0)
    assert_equal 300.0, qi.total_ht
    assert_equal 60.0, qi.total_tva
    assert_equal 360.0, qi.total_ttc
  end
end
