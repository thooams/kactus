# Seed items (catalog)
console_table = Item.find_or_create_by!(name: "Table de réunion")
console_chair = Item.find_or_create_by!(name: "Chaise ergonomique")
console_screen = Item.find_or_create_by!(name: "Écran 27 pouces")

# Draft quote with 3 line items
draft_quote = Quote.find_or_create_by!(name: "Mobilier bureau Lyon") do |q|
  q.locked_at = nil
end

if draft_quote.quote_items.empty?
  QuoteItem.create!(quote: draft_quote, item: console_table, quantity: 2, unit_price: 450.00, vat_rate: 20.0)
  QuoteItem.create!(quote: draft_quote, item: console_chair, quantity: 6, unit_price: 189.90, vat_rate: 20.0)
  QuoteItem.create!(quote: draft_quote, item: console_screen, quantity: 3, unit_price: 299.00, vat_rate: 20.0)
end

# Validated quote with 2 line items
validated_quote = Quote.find_or_create_by!(name: "Fournitures informatiques Paris") do |q|
  q.locked_at = 1.week.ago
end

if validated_quote.quote_items.empty?
  QuoteItem.create!(quote: validated_quote, item: console_screen, quantity: 5, unit_price: 299.00, vat_rate: 20.0)
  QuoteItem.create!(quote: validated_quote, item: console_chair, quantity: 10, unit_price: 189.90, vat_rate: 20.0)
end
