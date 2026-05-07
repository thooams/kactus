# ---------------------------------------------------------------------------
# Catalog items
# ---------------------------------------------------------------------------
ITEMS = [
  "Table de réunion",
  "Chaise ergonomique",
  "Écran 27 pouces",
  "Ordinateur portable",
  "Imprimante laser",
  "Scanner A4",
  "Téléphone IP",
  "Casque audio",
  "Webcam HD",
  "Clavier mécanique",
  "Souris sans fil",
  "Dock USB-C",
  "Lampe de bureau LED",
  "Caisson de rangement",
  "Tableau blanc magnétique",
].freeze

items = ITEMS.map { |name| Item.find_or_create_by!(name: name) }

# ---------------------------------------------------------------------------
# 20 quotes with varied items, quantities, prices and lock states
# ---------------------------------------------------------------------------
QUOTES_DATA = [
  {
    name: "Mobilier bureau Lyon",
    locked_at: nil,
    lines: [
      { item: "Table de réunion",       quantity: 2,  unit_price: 450.00, vat_rate: 20.0 },
      { item: "Chaise ergonomique",     quantity: 6,  unit_price: 189.90, vat_rate: 20.0 },
      { item: "Caisson de rangement",   quantity: 4,  unit_price: 95.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Fournitures informatiques Paris",
    locked_at: 2.weeks.ago,
    lines: [
      { item: "Écran 27 pouces",        quantity: 5,  unit_price: 299.00, vat_rate: 20.0 },
      { item: "Chaise ergonomique",     quantity: 10, unit_price: 189.90, vat_rate: 20.0 },
    ]
  },
  {
    name: "Équipement open-space Bordeaux",
    locked_at: nil,
    lines: [
      { item: "Ordinateur portable",    quantity: 8,  unit_price: 1199.00, vat_rate: 20.0 },
      { item: "Dock USB-C",             quantity: 8,  unit_price: 89.90,   vat_rate: 20.0 },
      { item: "Clavier mécanique",      quantity: 8,  unit_price: 129.00,  vat_rate: 20.0 },
      { item: "Souris sans fil",        quantity: 8,  unit_price: 49.90,   vat_rate: 20.0 },
    ]
  },
  {
    name: "Salle de réunion Nantes",
    locked_at: 1.month.ago,
    lines: [
      { item: "Tableau blanc magnétique", quantity: 3, unit_price: 210.00, vat_rate: 20.0 },
      { item: "Table de réunion",         quantity: 1, unit_price: 890.00, vat_rate: 20.0 },
      { item: "Chaise ergonomique",       quantity: 12, unit_price: 189.90, vat_rate: 20.0 },
      { item: "Téléphone IP",             quantity: 2,  unit_price: 75.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Poste de travail individuel Toulouse",
    locked_at: nil,
    lines: [
      { item: "Ordinateur portable",    quantity: 1,  unit_price: 1499.00, vat_rate: 20.0 },
      { item: "Écran 27 pouces",        quantity: 2,  unit_price: 299.00,  vat_rate: 20.0 },
      { item: "Clavier mécanique",      quantity: 1,  unit_price: 129.00,  vat_rate: 20.0 },
      { item: "Souris sans fil",        quantity: 1,  unit_price: 49.90,   vat_rate: 20.0 },
      { item: "Lampe de bureau LED",    quantity: 1,  unit_price: 39.90,   vat_rate: 20.0 },
    ]
  },
  {
    name: "Équipement accueil Strasbourg",
    locked_at: 3.days.ago,
    lines: [
      { item: "Téléphone IP",           quantity: 4,  unit_price: 75.00,  vat_rate: 20.0 },
      { item: "Imprimante laser",       quantity: 1,  unit_price: 349.00, vat_rate: 20.0 },
      { item: "Scanner A4",             quantity: 1,  unit_price: 199.00, vat_rate: 20.0 },
    ]
  },
  {
    name: "Renouvellement parc Marseille",
    locked_at: nil,
    lines: [
      { item: "Ordinateur portable",    quantity: 15, unit_price: 999.00,  vat_rate: 20.0 },
      { item: "Souris sans fil",        quantity: 15, unit_price: 49.90,   vat_rate: 20.0 },
      { item: "Clavier mécanique",      quantity: 15, unit_price: 129.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Salle formation Lille",
    locked_at: 1.week.ago,
    lines: [
      { item: "Ordinateur portable",    quantity: 20, unit_price: 849.00,  vat_rate: 20.0 },
      { item: "Webcam HD",              quantity: 20, unit_price: 59.90,   vat_rate: 20.0 },
      { item: "Casque audio",           quantity: 20, unit_price: 79.00,   vat_rate: 20.0 },
      { item: "Écran 27 pouces",        quantity: 10, unit_price: 299.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Bureau direction Rennes",
    locked_at: nil,
    lines: [
      { item: "Table de réunion",       quantity: 1,  unit_price: 1200.00, vat_rate: 20.0 },
      { item: "Chaise ergonomique",     quantity: 2,  unit_price: 350.00,  vat_rate: 20.0 },
      { item: "Lampe de bureau LED",    quantity: 2,  unit_price: 65.00,   vat_rate: 20.0 },
      { item: "Dock USB-C",             quantity: 1,  unit_price: 149.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Vidéoconférence Grenoble",
    locked_at: 5.days.ago,
    lines: [
      { item: "Webcam HD",              quantity: 6,  unit_price: 89.90,  vat_rate: 20.0 },
      { item: "Casque audio",           quantity: 6,  unit_price: 99.00,  vat_rate: 20.0 },
      { item: "Téléphone IP",           quantity: 3,  unit_price: 75.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Imprimerie réseau Montpellier",
    locked_at: nil,
    lines: [
      { item: "Imprimante laser",       quantity: 3,  unit_price: 449.00, vat_rate: 20.0 },
      { item: "Scanner A4",             quantity: 2,  unit_price: 249.00, vat_rate: 20.0 },
    ]
  },
  {
    name: "Flex office Nice",
    locked_at: 2.months.ago,
    lines: [
      { item: "Chaise ergonomique",     quantity: 30, unit_price: 179.00, vat_rate: 20.0 },
      { item: "Table de réunion",       quantity: 6,  unit_price: 520.00, vat_rate: 20.0 },
      { item: "Caisson de rangement",   quantity: 15, unit_price: 85.00,  vat_rate: 20.0 },
      { item: "Tableau blanc magnétique", quantity: 4, unit_price: 180.00, vat_rate: 20.0 },
    ]
  },
  {
    name: "Déploiement télétravail Clermont",
    locked_at: nil,
    lines: [
      { item: "Ordinateur portable",    quantity: 12, unit_price: 1099.00, vat_rate: 20.0 },
      { item: "Webcam HD",              quantity: 12, unit_price: 69.90,   vat_rate: 20.0 },
      { item: "Casque audio",           quantity: 12, unit_price: 79.00,   vat_rate: 20.0 },
      { item: "Dock USB-C",             quantity: 12, unit_price: 99.00,   vat_rate: 20.0 },
    ]
  },
  {
    name: "Atelier technique Rouen",
    locked_at: 10.days.ago,
    lines: [
      { item: "Scanner A4",             quantity: 4,  unit_price: 199.00, vat_rate: 5.5 },
      { item: "Imprimante laser",       quantity: 2,  unit_price: 399.00, vat_rate: 5.5 },
      { item: "Clavier mécanique",      quantity: 5,  unit_price: 115.00, vat_rate: 20.0 },
    ]
  },
  {
    name: "Réaménagement cafétéria Dijon",
    locked_at: nil,
    lines: [
      { item: "Table de réunion",       quantity: 4,  unit_price: 320.00, vat_rate: 10.0 },
      { item: "Chaise ergonomique",     quantity: 16, unit_price: 145.00, vat_rate: 10.0 },
      { item: "Lampe de bureau LED",    quantity: 6,  unit_price: 35.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Infrastructure réseau Angers",
    locked_at: 3.weeks.ago,
    lines: [
      { item: "Dock USB-C",             quantity: 20, unit_price: 89.90,  vat_rate: 20.0 },
      { item: "Téléphone IP",           quantity: 10, unit_price: 75.00,  vat_rate: 20.0 },
      { item: "Webcam HD",              quantity: 5,  unit_price: 59.90,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Pack onboarding Metz",
    locked_at: nil,
    lines: [
      { item: "Ordinateur portable",    quantity: 5,  unit_price: 1199.00, vat_rate: 20.0 },
      { item: "Souris sans fil",        quantity: 5,  unit_price: 49.90,   vat_rate: 20.0 },
      { item: "Clavier mécanique",      quantity: 5,  unit_price: 129.00,  vat_rate: 20.0 },
      { item: "Casque audio",           quantity: 5,  unit_price: 79.00,   vat_rate: 20.0 },
      { item: "Webcam HD",              quantity: 5,  unit_price: 59.90,   vat_rate: 20.0 },
    ]
  },
  {
    name: "Mobilier coworking Tours",
    locked_at: 1.day.ago,
    lines: [
      { item: "Chaise ergonomique",     quantity: 40, unit_price: 159.00, vat_rate: 20.0 },
      { item: "Table de réunion",       quantity: 8,  unit_price: 480.00, vat_rate: 20.0 },
      { item: "Caisson de rangement",   quantity: 20, unit_price: 75.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Studio podcast Le Mans",
    locked_at: nil,
    lines: [
      { item: "Casque audio",           quantity: 4,  unit_price: 149.00, vat_rate: 20.0 },
      { item: "Webcam HD",              quantity: 2,  unit_price: 99.00,  vat_rate: 20.0 },
      { item: "Lampe de bureau LED",    quantity: 4,  unit_price: 55.00,  vat_rate: 20.0 },
    ]
  },
  {
    name: "Poste comptabilité Reims",
    locked_at: 6.days.ago,
    lines: [
      { item: "Ordinateur portable",    quantity: 3,  unit_price: 1299.00, vat_rate: 20.0 },
      { item: "Écran 27 pouces",        quantity: 6,  unit_price: 279.00,  vat_rate: 20.0 },
      { item: "Imprimante laser",       quantity: 1,  unit_price: 549.00,  vat_rate: 20.0 },
      { item: "Scanner A4",             quantity: 1,  unit_price: 229.00,  vat_rate: 20.0 },
    ]
  },
].freeze

item_by_name = items.index_by(&:name)

QUOTES_DATA.each do |data|
  quote = Quote.find_or_create_by!(name: data[:name]) do |q|
    q.locked_at = data[:locked_at]
  end

  next if quote.quote_items.any?

  data[:lines].each do |line|
    QuoteItem.create!(
      quote: quote,
      item: item_by_name[line[:item]],
      quantity: line[:quantity],
      unit_price: line[:unit_price],
      vat_rate: line[:vat_rate]
    )
  end
end
