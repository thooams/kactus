require "test_helper"

class QuotesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @quote = quotes(:one)
  end

  # US1: Browse and Manage Quotes List

  test "index returns 200" do
    get quotes_url
    assert_response :success
  end

  test "index shows quotes ordered most recent first" do
    older = Quote.create!(name: "Older", created_at: 2.years.ago)
    newer = Quote.create!(name: "Newer", created_at: 1.year.ago)
    get quotes_url
    assert_response :success
    body = response.body
    assert body.index("Newer") < body.index("Older"), "Newer quote should appear before older"
  end

  test "index shows empty state when no quotes" do
    Quote.delete_all
    get quotes_url
    assert_response :success
    assert_match /Aucun devis/, response.body
  end

  # US2: Create a New Quote

  test "new returns success response" do
    get new_quote_url
    assert_response :success
  end

  test "create with valid params creates quote and returns turbo stream" do
    assert_difference("Quote.count") do
      post quotes_url, params: { quote: { name: "New Quote" } }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
  end

  test "create with blank name returns 422" do
    assert_no_difference("Quote.count") do
      post quotes_url, params: { quote: { name: "" } }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :unprocessable_entity
  end

  # US3: Edit an Existing Quote

  test "edit returns success response" do
    get edit_quote_url(@quote)
    assert_response :success
  end

  test "update with valid params updates quote and returns turbo stream" do
    patch quote_url(@quote), params: { quote: { name: "Updated Name" } }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal "Updated Name", @quote.reload.name
  end

  test "update with blank name returns 422" do
    patch quote_url(@quote), params: { quote: { name: "" } }, headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :unprocessable_entity
  end

  # US4: Delete a Quote

  test "destroy removes quote record" do
    assert_difference("Quote.count", -1) do
      delete quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
    assert_response :success
  end

  test "destroy removes all associated quote_items" do
    item = Item.create!(name: "Test Item")
    QuoteItem.create!(quote: @quote, item: item, quantity: 1, unit_price: 10.0, vat_rate: 20.0)
    assert_difference("QuoteItem.count", -1) do
      delete quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    end
  end

  test "destroy returns turbo stream removing the quote row" do
    delete quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /remove/, response.body
    assert_match /quote_#{@quote.id}/, response.body
  end

  # US5: Validate and Finalize a Quote

  test "lock sets locked_at on quote" do
    patch lock_quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_not_nil @quote.reload.locked_at
  end

  test "lock is idempotent - calling again on locked quote is safe" do
    @quote.update!(locked_at: 1.hour.ago)
    original_locked_at = @quote.locked_at
    patch lock_quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal original_locked_at.to_i, @quote.reload.locked_at.to_i
  end

  test "lock returns turbo stream with updated quote row" do
    patch lock_quote_url(@quote), headers: { "Accept" => "text/vnd.turbo-stream.html" }
    assert_response :success
    assert_equal "text/vnd.turbo-stream.html", response.media_type
    assert_match /quote_#{@quote.id}/, response.body
  end
end
