# Implementation Plan: Admin Quotes Dashboard

**Branch**: `001-admin-quotes-dashboard` | **Date**: 2026-05-07 | **Spec**: [spec.md](./spec.md)
**Input**: Feature specification from `specs/001-admin-quotes-dashboard/spec.md`

## Summary

Build an admin dashboard for full CRUD management of business quotes (devis). Each quote has line items (`QuoteItem`) linking it to a reusable item catalog (`Item`). Financial data (quantity, unit price HT, VAT rate) lives on `QuoteItem`. Item selection uses a combobox with search + create-if-not-exists (via `hotwire_combobox` gem). Quote editing always occurs in a Turbo Frame modal on the index page. Turbo Frames handle inline row editing; Stimulus handles live total calculation. UI follows reference design: light purple table header, lavender/green status badges, yellow CTAs, orange icon buttons. No authentication.

## Technical Context

**Language/Version**: Ruby 3.4.5  
**Primary Dependencies**: Rails 8.1.x, Turbo Rails, Stimulus Rails, Pagy, Simple Form, HAML, DaisyUI 5, Tailwind CSS 4.2, hotwire_combobox

**Storage**: SQLite (all environments)  
**Testing**: Rails built-in (Minitest) via `bin/rails test`  
**Target Platform**: Desktop web browser  
**Project Type**: Web application (admin dashboard)  
**Performance Goals**: Quote list loads in under 1s for 100 quotes; totals update client-side without server round-trip  
**Constraints**: No Node.js runtime; ImportMap ESM only; Propshaft asset pipeline; no external services  
**Scale/Scope**: Up to 100 quotes per Pagy page; line items unbounded per quote

## Constitution Check

*GATE: Must pass before Phase 0 research. Re-check after Phase 1 design.*

| Principle | Status | Notes |
|-----------|--------|-------|
| I. Rails Conventions First | PASS | Standard MVC, namespaced controller, nested resources, no service objects |
| II. Solid Ecosystem | PASS | No external services; background jobs/cache/WS not needed for this feature |
| III. SQLite Everywhere | PASS | `decimal` columns used (not PostgreSQL-specific); no raw SQL; indexes on `quote_id` FK |
| IV. Hotwire-First Frontend | PASS | Turbo Frames for inline row editing; Stimulus for live total calc; DaisyUI components; HAML; Simple Form; Pagy |
| V. CI Gates | GATE | `bin/ci` must pass: rubocop, brakeman, bundler-audit, importmap audit, rails test, db:seed:replant |

No violations. No Complexity Tracking required.

## Testing Requirements

**Non-negotiable**: every implementation task ships with tests. `bin/rails test` must pass at each step.

### Model Tests (`test/models/`)

| File | Coverage required |
|------|-------------------|
| `quote_test.rb` | `name` presence; `locked?` false when `locked_at` nil, true when set; cascade destroy removes all `quote_items`; `total_ht/tva/ttc` aggregate correctly; ordering (most recent first) |
| `quote_item_test.rb` | `quantity` presence + numericality (> 0, integer); `unit_price` presence + numericality (> 0); `vat_rate` inclusion in [0.0, 5.5, 10.0, 20.0]; `belongs_to :quote` + `belongs_to :item` required; `total_ht` = qty * price; `total_tva` = total_ht * rate/100; `total_ttc` = total_ht + total_tva; edge: vat=0.0 → ttc=ht |
| `item_test.rb` | `name` presence; `name` uniqueness (case-insensitive); `has_many :quote_items` |

### Controller Tests (`test/controllers/`)

| File | Actions to test |
|------|-----------------|
| `quotes_controller_test.rb` | `index`: list rendered, pagination present; `new`: Turbo Frame response; `create`: valid → quote created; invalid → form re-rendered; `edit`: Turbo Frame response; `update`: valid → name updated; invalid → form re-rendered; `destroy`: quote + all quote_items deleted, Turbo Stream removes row; `lock`: sets `locked_at`, second call safe |
| `quote_items_controller_test.rb` | `create`: valid → quote_item created, Turbo Stream response with new row + updated summary; invalid → error response; `edit`: Turbo Frame inline form; `update`: valid → row + summary updated; invalid → form re-rendered; `destroy`: row removed, summary updated |
| `items_controller_test.rb` | `index?q=`: returns matching items (case-insensitive); empty q returns items; `create`: creates item with new name; returns existing item if name already taken (idempotent); rejects blank name |

### Key Assertions

- **Financials**: use known values - qty=3, price=100.00, vat=20.0 → ht=300.00, tva=60.00, ttc=360.00
- **Cascade delete**: create quote with 2 items, destroy quote, assert `QuoteItem.count` dropped by 2
- **Lock**: locked quote `locked?` returns true; `locked_at` is not nil; edit controls absent
- **Turbo Stream format**: assert `format: :turbo_stream` responses contain correct stream actions and target IDs
- **Combobox search**: `GET /items?q=foo` returns only case-insensitive matches

## Project Structure

### Documentation (this feature)

```text
specs/001-admin-quotes-dashboard/
├── plan.md              # This file
├── research.md          # Phase 0 output
├── data-model.md        # Phase 1 output
├── contracts/
│   └── routes.md        # Phase 1 output
├── quickstart.md        # Phase 1 output
└── tasks.md             # Phase 2 output (via /speckit-tasks)
```

### Source Code (repository root)

```text
app/
├── controllers/
│   ├── application_controller.rb        (existing - include Pagy::Backend)
│   ├── quotes_controller.rb             (existing - replace scaffold with: index, new, create, edit, update, destroy, lock)
│   ├── quote_items_controller.rb        (new - create, edit, update, destroy)
│   └── items_controller.rb              (new - index [remote search], create [create-if-not-exists])
├── models/
│   ├── quote.rb                         (existing - add locked_at helpers, has_many :quote_items dependent: :destroy, aggregate methods)
│   ├── quote_item.rb                    (new - belongs_to :quote, belongs_to :item; validations; total_ht/tva/ttc methods)
│   └── item.rb                          (new - name presence + uniqueness; has_many :quote_items)
├── views/
│   ├── quotes/
│   │   ├── index.html.haml              (rewrite - paginated list + navbar + empty turbo_frame "modal")
│   │   ├── new.html.haml                (rewrite - new quote form inside turbo_frame "modal")
│   │   ├── edit.html.haml               (rewrite - quote edit inside turbo_frame "modal": title + items table + summary)
│   │   ├── _quote_row.html.haml         (new - single quote row, id="quote_#{id}", for Turbo Stream updates)
│   │   └── _summary.html.haml           (new - grand totals block, id="quote-#{id}-summary")
│   ├── quote_items/
│   │   ├── _item_row.html.haml          (new - read-only row in turbo_frame "quote_item_#{id}")
│   │   ├── _form_row.html.haml          (new - inline edit form row with Stimulus quote-totals)
│   │   └── _new_item_row.html.haml      (new - add-item form row at bottom, id="new-quote-item-row")
│   ├── items/
│   │   └── index.html.haml              (new - combobox options partial for hotwire_combobox remote search)
│   └── layouts/
│       └── application.html.haml        (convert from .erb - add dashboard navbar, DaisyUI shell)
├── javascript/
│   └── controllers/
│       └── quote_totals_controller.js   (new - Stimulus: live total_ht/ttc calc + French locale formatting)
db/
└── migrate/
    ├── YYYYMMDDHHMMSS_add_locked_at_to_quotes.rb   (new)
    ├── YYYYMMDDHHMMSS_create_items.rb               (new)
    └── YYYYMMDDHHMMSS_create_quote_items.rb         (new)
config/
└── routes.rb                            (update - resources :quotes with lock member, resources :quote_items nested, resources :items)
Gemfile                                  (update - add hotwire_combobox)
test/
├── models/
│   ├── quote_test.rb                    (update - locked?, aggregate methods)
│   ├── quote_item_test.rb               (new - validations, total methods)
│   └── item_test.rb                     (new - name presence, uniqueness)
└── controllers/
    ├── quotes_controller_test.rb        (update)
    ├── quote_items_controller_test.rb   (new)
    └── items_controller_test.rb         (new)
```

**Structure Decision**: No namespace - plain controllers at root. Existing scaffold `QuotesController` is rewritten in place. Layout converted to HAML with dashboard navbar and DaisyUI shell. Root stays `quotes#index`.
