# Tasks: Admin Quotes Dashboard

**Input**: Design documents from `specs/001-admin-quotes-dashboard/`
**Prerequisites**: plan.md, spec.md, research.md, data-model.md, contracts/routes.md

**Tests**: Explicitly required (SC-007) - every model, controller action, and business rule must be covered.

**Organization**: Tasks grouped by user story for independent implementation and testing.

## Format: `[ID] [P?] [Story] Description`

- **[P]**: Can run in parallel (different files, no unresolved dependencies)
- **[Story]**: Which user story this task belongs to (US1–US5)

---

## Phase 1: Setup (Shared Infrastructure)

**Purpose**: Add missing dependencies, update routing, convert layout. Must complete before any story work.

- [X] T001 Add `hotwire_combobox` gem to `Gemfile` and run `bundle install`
- [X] T002 Convert `app/views/layouts/application.html.erb` → `app/views/layouts/application.html.haml` with DaisyUI navbar (`navbar` component, app title link to root, "Nouveau devis" CTA button)
- [X] T003 Rewrite `config/routes.rb`: replace bare `resources :quotes` with `resources :quotes` + `member { patch :lock }` + nested `resources :quote_items, only: [:create, :edit, :update, :destroy]` + `resources :items, only: [:index, :create]`; keep root pointing to `quotes#index`
- [X] T004 Add `include Pagy::Backend` to `app/controllers/application_controller.rb`; add `include Pagy::Frontend` to `app/helpers/application_helper.rb`

---

## Phase 2: Foundational (Blocking Prerequisites)

**Purpose**: Migrations, models, and model tests. ALL must be complete before any user story phase.

**⚠️ CRITICAL**: No user story work can begin until this phase is complete.

### Migrations

- [X] T005 Generate and write migration `add_locked_at_to_quotes`: `add_column :quotes, :locked_at, :datetime` in `db/migrate/TIMESTAMP_add_locked_at_to_quotes.rb`
- [X] T006 [P] Generate and write migration `create_items`: `create_table :items` with `t.string :name, null: false` + `add_index :items, :name, unique: true` in `db/migrate/TIMESTAMP_create_items.rb`
- [X] T007 Generate and write migration `create_quote_items`: `create_table :quote_items` with `t.references :quote, null: false, foreign_key: true` + `t.references :item, null: false, foreign_key: true` + `t.integer :quantity, null: false` + `t.decimal :unit_price, precision: 10, scale: 2, null: false` + `t.decimal :vat_rate, precision: 4, scale: 1, null: false` + `t.timestamps` in `db/migrate/TIMESTAMP_create_quote_items.rb` (depends on T006)
- [X] T008 Run `bin/rails db:migrate` to apply all three migrations

### Models

- [X] T009 Create `app/models/item.rb`: `has_many :quote_items`; validates `name` presence; validates `name` uniqueness case-insensitively (`case_sensitive: false`)
- [X] T010 Create `app/models/quote_item.rb`: `belongs_to :quote`; `belongs_to :item`; `VAT_RATES = [0.0, 5.5, 10.0, 20.0].freeze`; validates `quantity` presence + numericality `greater_than: 0, only_integer: true`; validates `unit_price` presence + numericality `greater_than: 0`; validates `vat_rate` inclusion in `VAT_RATES`; instance methods `total_ht`, `total_tva`, `total_ttc` (depends on T009)
- [X] T011 Update `app/models/quote.rb`: add `has_many :quote_items, dependent: :destroy`; add `has_many :items, through: :quote_items`; add `validates :name, presence: true`; add `scope :recent, -> { order(created_at: :desc) }`; add instance methods `locked?` (`locked_at.present?`), `status_label`, `total_ht`, `total_tva`, `total_ttc` (aggregates over quote_items) (depends on T010)

### Model Tests

- [X] T012 [P] Write `test/models/item_test.rb`: test name presence validation; test name uniqueness (case-insensitive - "Widget" and "widget" conflict); test `has_many :quote_items` association
- [X] T013 [P] Write `test/models/quote_item_test.rb`: test `belongs_to :quote` required; test `belongs_to :item` required; test quantity presence + must be integer > 0 (reject 0, -1, 1.5); test unit_price presence + must be > 0 (reject 0, -5.0); test vat_rate inclusion (0.0, 5.5, 10.0, 20.0 valid; 15.0 invalid); test `total_ht` = qty * unit_price; test `total_tva` = total_ht * vat_rate / 100; test `total_ttc` = total_ht + total_tva; test vat_rate=0.0 edge case (ttc equals ht); test known values: qty=3, price=100.00, vat=20.0 → ht=300.00, tva=60.00, ttc=360.00
- [X] T014 Write `test/models/quote_test.rb`: test name presence validation; test `locked?` returns false when `locked_at` nil; test `locked?` returns true when `locked_at` set; test cascade destroy (create quote with 2 items, destroy quote, assert `QuoteItem.count` drops by 2); test `total_ht/tva/ttc` aggregate correctly across items; test `recent` scope returns most recent first (depends on T013 for aggregate tests)

**Checkpoint**: Run `bin/rails test test/models/` — all model tests must pass before proceeding.

---

## Phase 3: User Story 1 - Browse and Manage Quotes List (Priority: P1) 🎯 MVP

**Goal**: Admin can view all quotes in a paginated DaisyUI table with status badges and action buttons.

**Independent Test**: Navigate to `/` — quotes list renders with correct columns, pagination, empty state, and DaisyUI design tokens.

### Tests for User Story 1

- [X] T015 Write `test/controllers/quotes_controller_test.rb` — `index` action: GET `/quotes` returns 200; quotes ordered most recent first; page renders with Pagy pagination when > 20 quotes; empty state shown when no quotes exist

### Implementation for User Story 1

- [X] T016 [US1] Implement `QuotesController#index` in `app/controllers/quotes_controller.rb`: `@pagy, @quotes = pagy(Quote.recent)` — replace scaffold `Quote.all`
- [X] T017 [US1] Create `app/views/quotes/_quote_row.html.haml`: one `%tr` with `id: "quote_#{quote.id}"`; cells for "Devis ##{quote.id}", `quote.name`, status badge (DaisyUI `badge badge-soft` — lavender/purple for draft, `badge-success` for validated), edit button (pencil Iconify icon, orange `btn btn-sm btn-ghost`), delete button (trash icon, orange `btn btn-sm btn-ghost`)
- [X] T018 [US1] Rewrite `app/views/quotes/index.html.haml`: DaisyUI `table` with light purple header row (columns: Devis #, Nom, Statut, Actions); `tbody#quotes-list` iterating `_quote_row` partial; Pagy nav below table; "Nouveau devis" button (yellow `btn btn-warning`); empty state `%tr` when no quotes; `turbo_frame_tag "modal"` at bottom (hidden, empty) for modal overlay

**Checkpoint**: `bin/rails test test/controllers/quotes_controller_test.rb` passes. Open browser at `/` — table renders, pagination works, empty state visible.

---

## Phase 4: User Story 2 - Create a New Quote (Priority: P1)

**Goal**: Admin can create a quote by entering a name in a modal; quote appears in list without page reload.

**Independent Test**: Click "Nouveau devis" — modal opens; fill name; submit — modal closes, new quote row appears at top of list as "En cours d'édition".

### Tests for User Story 2

- [X] T019 [US2] Add to `test/controllers/quotes_controller_test.rb` — `new` action: GET `/quotes/new` returns Turbo Frame response with form; `create` action: POST with valid `quote[name]` creates Quote + returns Turbo Stream; POST with blank name returns 422 and re-renders form

### Implementation for User Story 2

- [X] T020 [US2] Implement `QuotesController#new` and `#create` in `app/controllers/quotes_controller.rb`: `new` renders inside `turbo_frame_tag "modal"`; `create` on success responds with Turbo Streams (prepend new `_quote_row` to `#quotes-list`, replace `#modal` with empty frame); on failure re-renders form with errors
- [X] T021 [US2] Create `app/views/quotes/new.html.haml`: wrapped in `turbo_frame_tag "modal"`; DaisyUI `modal` overlay; Simple Form for `Quote` with `name` field; "Créer le devis" submit button (yellow `btn btn-warning`); "← Annuler" link that clears modal frame

**Checkpoint**: `bin/rails test test/controllers/quotes_controller_test.rb` all pass. Browser: create a quote — it appears in list with draft badge.

---

## Phase 5: User Story 3 - Edit an Existing Quote (Priority: P2)

**Goal**: Admin opens quote edit modal, adds/edits/removes line items inline, totals update live, saves explicitly.

**Independent Test**: Click edit on a quote — modal opens with items table; add an item via combobox (search existing, create new); edit a row inline — totals update live; confirm row; "Enregistrer et quitter" — modal closes, quote row updated.

### Tests for User Story 3

- [X] T022 [US3] Add to `test/controllers/quotes_controller_test.rb` — `edit`: GET `/quotes/:id/edit` returns Turbo Frame response; `update`: PATCH with valid `quote[name]` updates + Turbo Stream response; PATCH with blank name returns 422
- [X] T023 [P] [US3] Write `test/controllers/quote_items_controller_test.rb`: `create` with valid params creates QuoteItem + returns Turbo Stream (new row + updated summary); `create` with invalid params returns 422; `edit` returns Turbo Frame with form; `update` valid → Turbo Frame row + Turbo Stream summary; `update` invalid → 422; `destroy` removes QuoteItem + Turbo Stream removes row + updates summary
- [X] T024 [P] [US3] Write `test/controllers/items_controller_test.rb`: `index?q=foo` returns items matching "foo" (case-insensitive); `index?q=` returns all items; `create` with new name creates Item + returns JSON `{id, name}`; `create` with existing name returns existing Item JSON (idempotent); `create` with blank name returns 422

### Implementation for User Story 3

- [X] T025 [US3] Implement `QuotesController#edit` and `#update` in `app/controllers/quotes_controller.rb`: `edit` renders inside `turbo_frame_tag "modal"` (guard: redirect if locked); `update` on success responds with Turbo Stream updating `#quote_#{id}` row; on failure re-renders form
- [X] T026 [US3] Create `app/views/quotes/_summary.html.haml`: card with `id="quote-#{quote.id}-summary"`; rows for Total HT, Total TVA (muted), Total TTC (bold); formatted with French locale (`number_to_currency`, locale: :fr)
- [X] T027 [US3] Create `app/views/quotes/edit.html.haml`: wrapped in `turbo_frame_tag "modal"`; DaisyUI `modal` overlay; quote name editable (Simple Form inline); "← Enregistrer et quitter" button (calls `quotes#update` then clears modal); DaisyUI table with light purple header (Article, Qte, PU HT, TVA, Total HT, Total TTC, Actions); `tbody#quote-items-tbody` iterating `_item_row` partials; `_new_item_row` at bottom; `_summary` partial bottom-right; status badge; "Valider le devis" button (yellow, shown only if draft)
- [X] T028 [US3] Create `app/views/quote_items/_item_row.html.haml`: `turbo_frame_tag "quote_item_#{quote_item.id}"`; read-only cells showing item name, qty, unit_price, vat_rate%, total_ht, total_ttc; edit button (pencil, orange); delete button (trash, orange, data-turbo-method: delete with confirm)
- [X] T029 [US3] Create `app/views/quote_items/_form_row.html.haml`: inside same `turbo_frame_tag "quote_item_#{quote_item.id}"`; Simple Form fields: hotwire_combobox for item (remote src: `items_path`), quantity input, unit_price input (with € suffix), vat_rate select (0%, 5.5%, 10%, 20%); Total HT + Total TTC display spans (Stimulus targets); yellow checkmark `btn btn-warning btn-sm` submit; attach `data-controller="quote-totals"` to row; actions wired to `quote-totals#calculate`
- [X] T030 [US3] Create `app/views/quote_items/_new_item_row.html.haml`: `id="new-quote-item-row"`; `turbo_frame_tag "new_quote_item"`; Simple Form `POST quote_quote_items_path`; same fields as `_form_row` (item combobox, qty, price, vat_rate select, total displays, yellow checkmark); dashed border add-article button below that expands the form
- [X] T031 [US3] Create `QuoteItemsController` in `app/controllers/quote_items_controller.rb`: `before_action` sets `@quote`; `create`: build + save QuoteItem, respond with Turbo Streams (append `_item_row` to `#quote-items-tbody`, replace `#new-quote-item-row` with reset form, replace `#quote-#{id}-summary`); `edit`: render `_form_row` inside Turbo Frame; `update`: save + respond with Turbo Frame `_item_row` + Turbo Stream `_summary`; `destroy`: destroy + Turbo Stream remove + update `_summary`; guard all write actions against locked quote
- [X] T032 [US3] Create `ItemsController` in `app/controllers/items_controller.rb`: `index`: `Item.where("name ILIKE ?", "%#{params[:q]}%").limit(20)` (SQLite: use `LIKE` case-insensitive with `PRAGMA case_sensitive_like = OFF` or lowercase both sides); render combobox options partial; `create`: `Item.find_or_create_by(name: params.dig(:item, :name)&.strip)`, respond with JSON `{id:, name:}`; return 422 on blank name
- [X] T033 [US3] Create `app/views/items/index.html.haml`: list of `hotwire_combobox` option elements for each item; include "Créer '{query}'" option at bottom when query not blank
- [X] T034 [US3] Create `app/javascript/controllers/quote_totals_controller.js`: Stimulus controller with targets `["quantity", "unitPrice", "vatRate", "totalHt", "totalTtc"]`; `calculate()` action: reads qty + price + vat, computes `total_ht = qty * price`, `total_ttc = total_ht * (1 + vat/100)`, formats with `Intl.NumberFormat('fr-FR', {style:'currency', currency:'EUR'})`, writes to display targets; register in `app/javascript/controllers/index.js`

**Checkpoint**: `bin/rails test test/controllers/quote_items_controller_test.rb test/controllers/items_controller_test.rb` pass. Browser: open edit modal, add item via combobox (create new name), see totals update live, save.

---

## Phase 6: User Story 4 - Delete a Quote (Priority: P3)

**Goal**: Admin deletes a quote with confirmation; row disappears from list; all line items removed.

**Independent Test**: Click trash icon on quote row — DaisyUI confirm modal appears; confirm — row removed from list; `QuoteItem.where(quote_id: id).count` = 0.

### Tests for User Story 4

- [X] T035 [US4] Add to `test/controllers/quotes_controller_test.rb` — `destroy`: DELETE `/quotes/:id` removes Quote record; removes all associated QuoteItems (assert count change); returns Turbo Stream removing `#quote_#{id}`; visiting destroyed quote's edit path returns 404

### Implementation for User Story 4

- [X] T036 [US4] Implement `QuotesController#destroy` in `app/controllers/quotes_controller.rb`: `@quote.destroy!`; respond with Turbo Stream `remove` targeting `#quote_#{id}` + `replace #modal` with empty frame
- [X] T037 [US4] Add DaisyUI confirm modal to `app/views/quotes/index.html.haml`: delete button in `_quote_row` partial opens modal with quote name in message; modal form posts DELETE with `data-turbo-method: :delete` to `quote_path`; "Annuler" button closes modal without action

**Checkpoint**: `bin/rails test test/controllers/quotes_controller_test.rb` all pass. Browser: delete a quote — row removed, QuoteItems gone.

---

## Phase 7: User Story 5 - Validate and Finalize a Quote (Priority: P3)

**Goal**: Admin validates a quote; status changes to "Validé"; all edit controls hidden permanently.

**Independent Test**: Click "Valider le devis" on draft quote — badge changes to green "Validé"; re-open quote modal — no edit buttons, no add-item row; `quote.locked_at` is not nil.

### Tests for User Story 5

- [X] T038 [US5] Add to `test/controllers/quotes_controller_test.rb` — `lock`: PATCH `/quotes/:id/lock` sets `locked_at` on Quote; returns Turbo Stream replacing `#quote_#{id}` with updated row showing "Validé" badge; calling lock again on already-locked quote is safe (no error, idempotent); locked quote's edit page redirects away or shows read-only view

### Implementation for User Story 5

- [X] T039 [US5] Implement `QuotesController#lock` in `app/controllers/quotes_controller.rb`: `@quote.update!(locked_at: Time.current) unless @quote.locked?`; respond with Turbo Stream replacing `#quote_#{id}` with updated `_quote_row` partial (now showing "Validé" badge, no edit/delete buttons for locked quotes - or keep delete only)
- [X] T040 [US5] Update `app/views/quotes/edit.html.haml` and `app/views/quote_items/_item_row.html.haml`: when `@quote.locked?` — hide "Valider le devis" button, hide per-row edit/delete buttons, hide `_new_item_row`, show "← Quitter" instead of "Enregistrer et quitter"; display read-only summary only

**Checkpoint**: `bin/rails test test/controllers/quotes_controller_test.rb` all pass. Browser: validate quote — badge turns green, reopen — no edit controls.

---

## Phase 8: Polish & Cross-Cutting Concerns

**Purpose**: Seeds, CI gate, final validation.

- [X] T041 Update `db/seeds.rb`: create 3 sample Items, 2 Quotes (1 draft with 3 QuoteItems, 1 validated with 2 QuoteItems); verify `bin/rails db:seed:replant` runs without error
- [X] T042 Run `bin/rubocop` and fix all offenses across all new/modified files
- [X] T043 Run `bin/brakeman --quiet` and resolve any warnings
- [X] T044 Run full `bin/ci` — all 6 gates must pass: rubocop, brakeman, bundler-audit, importmap audit, rails test, db:seed:replant
- [X] T045 Manual walkthrough of `quickstart.md` workflows in browser: create quote, add items via combobox (search + create new), edit inline with live totals, validate quote, delete quote

---

## Dependencies & Execution Order

### Phase Dependencies

- **Phase 1 (Setup)**: No dependencies — start immediately
- **Phase 2 (Foundational)**: Depends on Phase 1 — BLOCKS all user stories
- **Phase 3 (US1)**: Depends on Phase 2
- **Phase 4 (US2)**: Depends on Phase 2; shares `quotes_controller.rb` with US1 — sequential after US1
- **Phase 5 (US3)**: Depends on Phase 2; can start after US1 layout is in place
- **Phase 6 (US4)**: Depends on Phase 3 (`_quote_row` partial); sequential
- **Phase 7 (US5)**: Depends on Phase 5 (edit modal); sequential
- **Phase 8 (Polish)**: Depends on all story phases

### User Story Dependencies

- **US1 (P1)**: After Phase 2 — no story dependencies
- **US2 (P1)**: After Phase 2 — no story dependencies (but shares controller file with US1)
- **US3 (P2)**: After Phase 2 — no story dependencies (new controllers)
- **US4 (P3)**: After US1 (needs `_quote_row` partial)
- **US5 (P3)**: After US3 (needs edit modal view)

### Within Each Phase

- Migrations (T005–T007) → Run migrate (T008) → Models (T009–T011) → Model tests (T012–T014)
- Tests BEFORE implementation within each story phase (TDD)
- Models before controllers; controllers before views; views before Stimulus

### Parallel Opportunities

- T005 + T006 (migration files): different files — write in parallel
- T012 + T013 (item_test + quote_item_test): different files — write in parallel
- T023 + T024 (quote_items_controller_test + items_controller_test): different files — write in parallel
- T028 + T029 + T030 (view partials): different files — write in parallel
- T031 + T032 (ItemsController + items view): different files — write in parallel

---

## Parallel Example: Phase 5 (US3)

```bash
# Tests (write in parallel - different files):
Task T023: "Write test/controllers/quote_items_controller_test.rb"
Task T024: "Write test/controllers/items_controller_test.rb"

# View partials (write in parallel after T027):
Task T028: "Create app/views/quote_items/_item_row.html.haml"
Task T029: "Create app/views/quote_items/_form_row.html.haml"
Task T030: "Create app/views/quote_items/_new_item_row.html.haml"
Task T033: "Create app/views/items/index.html.haml"

# Controller + Stimulus (independent files):
Task T031: "Create app/controllers/items_controller.rb"
Task T034: "Create app/javascript/controllers/quote_totals_controller.js"
```

---

## Implementation Strategy

### MVP First (US1 + US2)

1. Complete Phase 1 (Setup) + Phase 2 (Foundational)
2. Complete Phase 3 (US1: list view)
3. Complete Phase 4 (US2: create quote)
4. **STOP and VALIDATE**: quotes list + create fully working
5. Demo: list, create, Turbo Frame modal, pagination

### Incremental Delivery

1. Setup + Foundational → foundation ready
2. US1 → readable quotes list (MVP slice)
3. US2 → create quotes (full create loop)
4. US3 → inline edit + line items + combobox (core edit experience)
5. US4 → delete quotes (cleanup)
6. US5 → validate/lock quotes (workflow closure)
7. Polish → CI green, seeds, manual walkthrough

---

## Notes

- SQLite `LIKE` is case-insensitive by default for ASCII — use `item.name LIKE ?` with `%#{q}%` for combobox search; test with mixed case
- `hotwire_combobox` async mode requires `items#index` to return the combobox-specific HTML partial, not a full page
- All Turbo Stream responses need `format.turbo_stream` block in controller `respond_to`
- Locked quotes: guard all `QuoteItemsController` write actions with `redirect_to quote_path(@quote), alert: "Devis validé"` if `@quote.locked?`
- French locale currency: add `fr` locale to `config/locales/` or use `number_to_currency(amount, unit: '€', separator: ',', delimiter: ' ', format: '%n %u')`
- `[P]` tasks = different files, no unresolved dependencies — safe to parallelize
