require "test_helper"

class ItemsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @item = items(:one)
  end

  test "index with query returns matching items case-insensitively" do
    get items_url, params: { q: "widget" }
    assert_response :success
    assert_match /Widget Pro/, response.body
    assert_no_match /Gadget Plus/, response.body
  end

  test "index with uppercase query matches case-insensitively" do
    get items_url, params: { q: "WIDGET" }
    assert_response :success
    assert_match /Widget Pro/, response.body
  end

  test "index with empty query returns all items" do
    get items_url, params: { q: "" }
    assert_response :success
    assert_match /Widget Pro/, response.body
    assert_match /Gadget Plus/, response.body
  end

  test "create with new name creates item and returns JSON" do
    assert_difference("Item.count") do
      post items_url, params: { item: { name: "Brand New Item" } }
    end
    assert_response :success
    json = JSON.parse(response.body)
    assert_equal "Brand New Item", json["name"]
    assert json["id"].present?
  end

  test "create with existing name returns existing item and is idempotent" do
    assert_no_difference("Item.count") do
      post items_url, params: { item: { name: "Widget Pro" } }
    end
    assert_response :success
    json = JSON.parse(response.body)
    assert_equal @item.id, json["id"]
    assert_equal "Widget Pro", json["name"]
  end

  test "create with blank name returns 422" do
    assert_no_difference("Item.count") do
      post items_url, params: { item: { name: "" } }
    end
    assert_response :unprocessable_entity
  end
end
