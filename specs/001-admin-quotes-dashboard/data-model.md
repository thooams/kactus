# Data Model: Admin Quotes Dashboard

**Date**: 2026-05-07 | **Branch**: `001-admin-quotes-dashboard`

## Entities

### Quote

Represents a business quotation document.

| Column | Type | Constraints | Notes |
|--------|------|-------------|-------|
| `id` | integer | PK, auto-increment | Display as "Devis ##{id}" |
| `name` | string | NOT NULL | Quote title (existing column) |
| `locked_at` | datetime | nullable | NULL = draft; non-NULL = validated (permanent) |
| `created_at` | datetime | NOT NULL | Default sort (DESC) |
| `updated_at` | datetime | NOT NULL | |

**Derived state**:
- `locked?` → `locked_at.present?`
- `status_label` → `locked? ? "Validé" : "En cours d'édition"`

**Validations**:
- `name` presence

**Associations**:
- `has_many :quote_items, dependent: :destroy`

**Computed aggregates** (not stored, computed from associated `quote_items`):
- `total_ht` = sum of `quote_item.total_ht`
- `total_tva` = sum of `quote_item.total_tva`
- `total_ttc` = sum of `quote_item.total_ttc`

**Scopes**:
- `order(created_at: :desc)` for index

---

### Item

Reusable item catalog. Stores only the product name. Financial data (price, VAT) lives on `QuoteItem`, not here, because pricing may vary per quote.

| Column | Type | Constraints | Notes |
|--------|------|-------------|-------|
| `id` | integer | PK, auto-increment | |
| `name` | string | NOT NULL, unique | Article name - searchable via combobox |
| `created_at` | datetime | NOT NULL | |
| `updated_at` | datetime | NOT NULL | |

**Validations**:
- `name` presence, uniqueness (case-insensitive)

**Associations**:
- `has_many :quote_items`

**Usage**: combobox searches this table by name. If name not found, new `Item` is created on the fly before creating the `QuoteItem`.

---

### QuoteItem

Line item linking a Quote to an Item. Carries all financial data for that specific usage (quantity, price, VAT rate may differ from any "default" values).

| Column | Type | Constraints | Notes |
|--------|------|-------------|-------|
| `id` | integer | PK, auto-increment | |
| `quote_id` | integer | NOT NULL, FK → quotes.id | Indexed |
| `item_id` | integer | NOT NULL, FK → items.id | Indexed |
| `quantity` | integer | NOT NULL | Must be > 0 |
| `unit_price` | decimal(10,2) | NOT NULL | Must be > 0; stored in euros HT |
| `vat_rate` | decimal(4,1) | NOT NULL | One of: 0.0, 5.5, 10.0, 20.0 |
| `created_at` | datetime | NOT NULL | |
| `updated_at` | datetime | NOT NULL | |

**Indexes**: `index_quote_items_on_quote_id`, `index_quote_items_on_item_id`

**Validations**:
- `quantity` presence, numericality: `{ greater_than: 0, only_integer: true }`
- `unit_price` presence, numericality: `{ greater_than: 0 }`
- `vat_rate` inclusion in `[0.0, 5.5, 10.0, 20.0]`
- `quote` presence (belongs_to default)
- `item` presence (belongs_to default)

**Associations**:
- `belongs_to :quote`
- `belongs_to :item`

**Computed methods** (not stored):
- `total_ht` = `quantity * unit_price`
- `total_tva` = `total_ht * vat_rate / 100`
- `total_ttc` = `total_ht + total_tva`

**Constants**:
```ruby
VAT_RATES = [0.0, 5.5, 10.0, 20.0].freeze
```

---

## State Machine

```
Quote state:

  [locked_at = nil]             [locked_at = timestamp]
  "En cours d'édition"    →     "Validé"
       (draft)                   (validated, permanent)

Transition: PATCH /admin/quotes/:id/lock
  - Sets locked_at = Time.current
  - One-way: no revert
  - Locks: title edit, add item, edit item, delete item
  - Unlocks: read-only view only
```

---

## Migrations Required

### 1. Add `locked_at` to `quotes`

```ruby
class AddLockedAtToQuotes < ActiveRecord::Migration[8.1]
  def change
    add_column :quotes, :locked_at, :datetime
  end
end
```

### 2. Create `items`

```ruby
class CreateItems < ActiveRecord::Migration[8.1]
  def change
    create_table :items do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :items, :name, unique: true
  end
end
```

### 3. Create `quote_items`

```ruby
class CreateQuoteItems < ActiveRecord::Migration[8.1]
  def change
    create_table :quote_items do |t|
      t.references :quote, null: false, foreign_key: true
      t.references :item, null: false, foreign_key: true
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.decimal :vat_rate, precision: 4, scale: 1, null: false
      t.timestamps
    end
  end
end
```

---

## Entity Relationship

```
quotes                     items
  id PK                      id PK
  name               ┌──     name (unique)
  locked_at          │       created_at
  created_at         │       updated_at
  updated_at         │
    |                │
    | has_many       │ belongs_to
    |                │
quote_items ─────────┘
  id PK
  quote_id FK → quotes.id
  item_id  FK → items.id
  quantity
  unit_price
  vat_rate
  created_at
  updated_at
```

---

## Combobox: Item Search + Create-if-Not-Exists

When adding a line item to a quote:

1. User types in combobox → `GET /admin/items?q={term}` returns matching `Item` records
2. If match found → user selects → `item_id` populated in hidden field
3. If no match → dropdown shows "Créer '{name}'" option
4. User selects "Créer" → `POST /admin/items` with `{name}` → creates `Item`, returns its `id` to combobox
5. `QuoteItem` form is submitted with `item_id` + `quantity` + `unit_price` + `vat_rate`
