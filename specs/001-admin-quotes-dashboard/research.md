# Research: Admin Quotes Dashboard

**Date**: 2026-05-07 | **Branch**: `001-admin-quotes-dashboard`

## Decision 1: Inline Row Editing Pattern

**Decision**: Turbo Frames per `quote_item` row.

Each line item row is wrapped in `turbo_frame_tag "quote_item_#{id}"`. The edit (pencil) button targets that frame and loads the edit form partial inline - no full page reload. Confirm (checkmark) button submits `PATCH`, server responds with the updated read-only row inside the frame + a Turbo Stream replacing `#quote-#{id}-summary` to refresh grand totals.

**Rationale**: Turbo Frames are the Hotwire-native solution for inline partial updates. Matches constitution Principle IV (Turbo over custom JS).

**Alternatives considered**:
- Full-page form submit (rejected: violates SC-002 no-reload requirement)
- Stimulus-only client state (rejected: no persistence, unnecessary complexity)

---

## Decision 2: Real-Time Total Calculation

**Decision**: Stimulus controller (`quote-totals`) on the inline edit form row.

When `quantity`, `unit_price`, or `vat_rate` inputs fire an `input` event, the controller reads all three values and computes:
- `total_ht = qty * price`
- `total_ttc = total_ht * (1 + vat / 100)`

Targets are updated immediately in the same row. No server call. Server re-computes on save for persistence.

**Rationale**: Client-side is instant - satisfies SC-002 ("without requiring a page reload"). Avoids server round-trip latency for live preview.

**Alternatives considered**:
- Turbo Stream refresh on each keystroke (rejected: latency, flicker)
- Store computed values in DB (rejected: derived values should not be stored)

---

## Decision 3: Grand Total Summary

**Decision**: Server-computed summary via Turbo Stream after each item save/delete.

After any `QuoteItem` create/update/destroy, the controller appends a Turbo Stream replacing `#quote-{id}-summary` with the freshly computed grand totals partial. Totals computed in `Quote` model via `has_many` aggregation over `QuoteItem#total_ht/tva/ttc`.

**Rationale**: Grand totals reflect only persisted data. Avoids client-side aggregation across rows (brittleness risk with multiple frames).

---

## Decision 4: Quote Edit in Modal (Turbo Frame)

**Decision**: Quote edit view loads in a Turbo Frame modal on the index page.

The `admin/quotes/index.html.haml` includes a `turbo_frame_tag "modal"` at the bottom (hidden by default, shown when populated). Edit/Show links on quote rows target `"modal"`. The `edit` and `show` actions render their views wrapped in `turbo_frame_tag "modal"`. DaisyUI `modal` component provides the overlay styling.

"← Quitter" / "Enregistrer et quitter" buttons close the modal and trigger a Turbo Stream refresh of the quotes list (or redirect within the frame to clear it).

**Rationale**: Spec requires "editing always on the same page". Turbo Frame modal is the Hotwire-native pattern for this - no JavaScript modal library needed. One page, one URL, modal content loaded on demand.

**Alternatives considered**:
- Separate `/admin/quotes/:id/edit` page (rejected: user requirement is same-page editing)
- Stimulus modal with fetch (rejected: more JS than needed; Turbo Frame is declarative)

---

## Decision 5: Delete Confirmation

**Decision**: DaisyUI modal dialog for quote deletion, triggered via Turbo Frame or inline.

Delete button on quote row opens a DaisyUI `modal` with a confirm message. Modal contains a Turbo method=DELETE form. No browser `confirm()` (unstyled, inconsistent with DaisyUI design).

For quote item deletion: inline confirmation within the same modal context.

---

## Decision 6: Quote Number Display

**Decision**: Use Rails auto-increment `id` displayed as `"Devis ##{quote.id}"`.

No separate `number` column. `id` is guaranteed unique, sequential, auto-incremented. Display formatting is a pure view concern.

**Alternatives considered**:
- Separate `number` counter column (rejected: migration overhead + race condition risk)
- UUID (rejected: not sequential, unreadable)

---

## Decision 7: Price Storage

**Decision**: `unit_price` as `decimal(10, 2)` in SQLite (NUMERIC affinity).

SQLite NUMERIC handles 2-decimal currency correctly. No float rounding issues. No monetize gem needed.

---

## Decision 8: VAT Rate Storage

**Decision**: `vat_rate` as `decimal(4, 1)` on `quote_items`. Values: `0.0, 5.5, 10.0, 20.0`. Model validates inclusion.

**Rationale**: Decimal matches display value exactly. Simple 4-option select.

---

## Decision 9: Item Catalog + Combobox

**Decision**: Separate `items` table (name catalog). `quote_items` holds `item_id` FK + financial data (quantity, unit_price, vat_rate). Combobox implemented via `hotwire_combobox` gem with **remote/async search** (server-side, not client-side filtering).

`hotwire_combobox` provides an accessible combobox with Stimulus, compatible with ImportMap (no npm). Uses `async_combobox_tag` helper for remote search.

- **Remote search (mandatory)**: `GET /admin/items?q={term}` → server queries `items` table by name, returns matching items as combobox option HTML. Remote is required because newly created items must appear immediately without page reload - a local/static option list would miss items created in the same session.
- Create-if-not-exists: when user enters a name with no match, "Créer '{name}'" option appears → creates item via `POST /admin/items` → returns new item id to combobox
- On selection: hidden `quote_item[item_id]` populated

**Rationale**: Items are reusable across quotes (catalog model). Price/VAT per usage because they may differ per quote context. `hotwire_combobox` is the only ImportMap-compatible combobox with autocomplete + create-new support in the Rails ecosystem.

**Alternatives considered**:
- tom-select / select2 (rejected: npm required, violates constitution Principle IV)
- Custom Stimulus combobox from scratch (rejected: accessibility complexity, maintenance burden; hotwire_combobox already solves this)
- Single `quote_items` table with inline `title` string (rejected: user spec requires relational model with separate `items` catalog)

---

## Decision 10: No Namespace

**Decision**: Plain controllers at root level. `QuotesController`, `QuoteItemsController`, `ItemsController` - no `Admin::` prefix, no `admin/` route scope. Application layout converted to HAML with DaisyUI dashboard chrome (navbar, sidebar stub) for admin look.

**Rationale**: No authentication, no users. Namespace adds directory depth and class complexity for zero functional benefit. Admin aesthetic is purely layout/CSS concern.

---

## Decision 11: Pagy Configuration

**Decision**: Include `Pagy::Backend` in `ApplicationController`. 20 items per page on quotes index. `pagy_nav` helper with DaisyUI `join` pagination styling.

---

## Decision 12: Layout

**Decision**: Dedicated `layouts/admin.html.haml` for admin namespace.

**Rationale**: Admin chrome differs from potential public views. Keeps admin presentation isolated.
