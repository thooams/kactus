require "test_helper"

class QuoteItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @quote = quotes(:one)
    @item = Item.create!(name: "Test Widget")
  end

  test "create with valid params creates quote_item and returns turbo stream" do
    assert_difference("QuoteItem.count") do
      post quote_quote_items_url(@quote),
           params: { quote_item: { item_id: @item.id, quantity: 2, unit_price: 99.99, vat_rate: 20.0 } },
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /quote-items-tbody/, response.body
    assert_match /quote-#{@quote.id}-summary/, response.body
  end

  test "create with invalid params returns 422" do
    assert_no_difference("QuoteItem.count") do
      post quote_quote_items_url(@quote),
           params: { quote_item: { item_id: @item.id, quantity: -1, unit_price: 99.99, vat_rate: 20.0 } },
           headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :unprocessable_entity
  end

  test "edit returns turbo frame with form" do
    quote_item = QuoteItem.create!(quote: @quote, item: @item, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    get edit_quote_quote_item_url(@quote, quote_item), headers: { "Turbo-Frame" => "quote_item_#{quote_item.id}" }
    assert_response :success
  end

  test "update with valid params returns turbo stream with row and summary" do
    quote_item = QuoteItem.create!(quote: @quote, item: @item, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    patch quote_quote_item_url(@quote, quote_item),
          params: { quote_item: { quantity: 3, unit_price: 75.0, vat_rate: 20.0 } },
          headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /quote_item_#{quote_item.id}/, response.body
    assert_match /quote-#{@quote.id}-summary/, response.body
  end

  test "update with invalid params returns 422" do
    quote_item = QuoteItem.create!(quote: @quote, item: @item, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    patch quote_quote_item_url(@quote, quote_item),
          params: { quote_item: { quantity: -1, unit_price: 50.0, vat_rate: 10.0 } },
          headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :unprocessable_entity
  end

  test "destroy removes quote_item and returns turbo stream" do
    quote_item = QuoteItem.create!(quote: @quote, item: @item, quantity: 1, unit_price: 50.0, vat_rate: 10.0)
    assert_difference("QuoteItem.count", -1) do
      delete quote_quote_item_url(@quote, quote_item), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :success
    assert_match /remove/, response.body
    assert_match /quote_item_#{quote_item.id}/, response.body
    assert_match /quote-#{@quote.id}-summary/, response.body
  end
end
