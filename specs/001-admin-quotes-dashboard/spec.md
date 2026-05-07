# Feature Specification: Admin Quotes Dashboard

**Feature Branch**: `001-admin-quotes-dashboard`
**Created**: 2026-05-07
**Status**: Draft
**Input**: User description: "Génère moi une interface admin dashboard qui permet de CRUD des quotes en utilisant DaisyUI dont le design système ressemble à l'image"

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Browse and Manage Quotes List (Priority: P1)

An admin visits the quotes dashboard and sees all existing quotes in a structured table. The table displays quote metadata (title, status, totals) at a glance. The admin can identify which quotes need action.

**Why this priority**: Core read functionality - without listing quotes, no other operation is accessible. Delivers immediate value as a read-only view before any write operations are implemented.

**Independent Test**: Can be fully tested by navigating to `/admin/quotes` and verifying the quote list renders with correct columns and data.

**Acceptance Scenarios**:

1. **Given** quotes exist in the system, **When** admin navigates to the quotes dashboard, **Then** all quotes are displayed in a table with columns: Article, Quantity, Unit Price (HT), VAT, Total HT, Total TTC, and action buttons.
2. **Given** no quotes exist, **When** admin navigates to the quotes dashboard, **Then** an empty state message is shown with a prompt to create the first quote.
3. **Given** the dashboard is loaded, **When** admin views the summary row, **Then** grand totals (Total HT, Total TVA, Total TTC) are displayed at the bottom right.

---

### User Story 2 - Create a New Quote (Priority: P1)

An admin creates a new quote by entering a title and adding line items (articles). Each line item has a title, quantity, unit price, and VAT rate. Totals are computed automatically. The admin saves the quote.

**Why this priority**: Core create operation - the primary business action. Required to populate the system with data.

**Independent Test**: Can be fully tested by clicking "Add quote", filling in fields, and verifying the saved quote appears in the list.

**Acceptance Scenarios**:

1. **Given** the admin is on the dashboard, **When** they click "New quote", **Then** a new quote form opens with a title field and an empty line items table.
2. **Given** the admin fills in article title, quantity, unit price, and VAT rate, **When** they confirm the line, **Then** Total HT and Total TTC are calculated automatically and displayed.
3. **Given** the admin has filled required fields, **When** they click "Save quote", **Then** the quote is saved and the admin is redirected to the quotes list.
4. **Given** required fields are missing, **When** the admin tries to save, **Then** inline validation messages appear without submitting.

---

### User Story 3 - Edit an Existing Quote (Priority: P2)

An admin opens an existing quote to modify its title or any of its line items. They can update quantities, prices, VAT rates, add new lines, or remove existing ones. Changes are reflected in real-time totals.

**Why this priority**: Quotes evolve - editing is essential for real-world use. Depends on create (P1) being functional first.

**Independent Test**: Can be fully tested by clicking the edit icon on a quote row, modifying a field, saving, and verifying the change persists.

**Acceptance Scenarios**:

1. **Given** a quote exists, **When** admin clicks the edit (pencil) icon on a line item, **Then** that row enters edit mode with inline fields pre-filled with current values.
2. **Given** a line item is in edit mode, **When** admin changes the quantity or price, **Then** totals update automatically before saving.
3. **Given** the admin clicks "+ Add an article", **When** they fill in the new line form at the bottom and confirm, **Then** the new line is added and totals recalculate.
4. **Given** the admin clicks the delete (trash) icon on a line, **When** confirmed, **Then** the line is removed and totals update.

---

### User Story 4 - Delete a Quote (Priority: P3)

An admin permanently removes a quote from the system. The system asks for confirmation before deletion to prevent accidental data loss.

**Why this priority**: Cleanup functionality - useful but not blocking core workflows. Can be deferred without impeding core value.

**Independent Test**: Can be fully tested by clicking delete on a quote, confirming the dialog, and verifying the quote no longer appears in the list.

**Acceptance Scenarios**:

1. **Given** a quote exists in the list, **When** admin clicks the delete action, **Then** a confirmation prompt appears warning that the action is irreversible.
2. **Given** the confirmation prompt is shown, **When** admin confirms, **Then** the quote and all its line items are permanently removed.
3. **Given** the confirmation prompt is shown, **When** admin cancels, **Then** nothing is deleted and the list remains unchanged.

---

### User Story 5 - Validate and Finalize a Quote (Priority: P3)

An admin marks a completed quote as validated ("Valider le devis"). The quote status changes from "En cours d'édition" to validated, and editing is locked.

**Why this priority**: Business workflow closure - important for quote lifecycle but can be implemented after core CRUD is stable.

**Independent Test**: Can be fully tested by clicking "Valider le devis" on a quote in edit mode and verifying the status badge changes and edit controls are disabled.

**Acceptance Scenarios**:

1. **Given** a quote is in "En cours d'édition" status, **When** admin clicks "Valider le devis", **Then** the quote status updates to "Validé" and the action button is no longer available.
2. **Given** a quote is validated, **When** admin views it, **Then** no edit or add-line controls are shown - only read-only data.

---

### Edge Cases

- What happens when a quantity of 0 is entered? System must reject it with a validation message.
- What happens if the unit price is negative? System must reject negative prices.
- What happens when VAT rate is not selected? System must require VAT selection before saving a line.
- How does the system handle very large totals (e.g., millions)? Totals must format correctly with locale-appropriate separators.
- What happens if two admins edit the same quote simultaneously? Last save wins (no real-time conflict resolution in v1).

## Requirements *(mandatory)*

### Functional Requirements

- **FR-001**: System MUST display all quotes in a paginated list ordered by creation date descending (most recent first), with pagination controls. Each quote shows its sequential number ("Devis #NNN"), title, status badge, and per-row action buttons (edit, delete).
- **FR-002**: System MUST allow admins to create a new quote with a title and one or more line items.
- **FR-003**: Each line item MUST capture: article (selected from item catalog via combobox with search + create-if-not-exists), quantity (positive integer), unit price HT (positive decimal), and VAT rate (selectable from predefined options: 0%, 5.5%, 10%, 20%). Financial data (quantity, unit price, VAT) is stored on the line item, not the item catalog.
- **FR-004**: System MUST automatically calculate and display Total HT (quantity x unit price) and Total TTC (Total HT + VAT amount) for each line item.
- **FR-005**: System MUST display a summary block with grand Total HT, Total TVA, and Total TTC aggregated across all line items.
- **FR-006**: System MUST allow inline editing of each line item via an edit (pencil) button that transforms the row into editable fields.
- **FR-007**: System MUST allow admins to add a new line item via a persistent "+ Add an article" button at the bottom of the line items table.
- **FR-008**: System MUST allow admins to delete individual line items with a confirmation step.
- **FR-009**: System MUST allow admins to delete an entire quote with a confirmation step.
- **FR-010**: System MUST display a quote status badge ("En cours d'édition" or "Validé") next to the quote title, derived from the presence of `locked_at`.
- **FR-011**: System MUST allow admins to validate a quote ("Valider le devis"), setting `locked_at` to the current timestamp - this is permanent and cannot be reversed.
- **FR-012**: System MUST validate all required fields before saving - empty article titles, zero/negative quantities, zero/negative prices, and missing VAT rates MUST be rejected with inline error messages.
- **FR-013**: System MUST provide a "Save and exit" (Enregistrer et quitter) action that persists the current quote state and returns to the quotes list. Data is NOT auto-saved - unsaved changes are lost if the user navigates away without saving.
- **FR-014**: Each line item MUST be individually confirmed (via the yellow checkmark button) before it is staged for save - unconfirmed line edits are discarded on exit.

### Key Entities

- **Quote**: Represents a business quotation. Has an auto-incremented sequential number displayed as "Devis #NNN", a title (name), creation date, a `locked_at` timestamp (null = draft "En cours d'édition", non-null = validated "Validé" - permanent, no revert), and owns a collection of line items. Deleting a quote cascades to delete all its line items. Aggregates financial totals.
- **Item**: Reusable article catalog entry. Has only a name (unique). Searchable via combobox; created on the fly if not found. Pricing lives on the line item, not here.
- **Line Item (QuoteItem)**: Relational entity linking a Quote to an Item. Carries: item reference, quantity (positive integer), unit price HT (positive decimal), VAT rate (one of 0%, 5.5%, 10%, 20%). Computed: Total HT, Total TVA, Total TTC. Validated on all fields before save.
- **VAT Rate**: Fixed set of allowed values: 0%, 5.5%, 10%, 20%. Stored as decimal on each line item.

## Success Criteria *(mandatory)*

### Measurable Outcomes

- **SC-001**: An admin can create a complete quote with 5 line items in under 3 minutes from the dashboard.
- **SC-002**: All financial totals (per-line and summary) update without requiring a page reload when any quantity, price, or VAT field changes.
- **SC-003**: 100% of required field validations are enforced before any save operation - no invalid data can be persisted.
- **SC-004**: An admin can locate, edit, and save changes to an existing quote in under 2 minutes.
- **SC-005**: The dashboard correctly displays quotes list and handles up to 100 quotes without visible performance degradation.
- **SC-006**: The visual design matches the reference: lavender/purple accent for status badges, yellow/gold primary action buttons, orange icon buttons for per-row edit/delete actions, clean white table with light purple header row.
- **SC-007**: Every model, controller action, and critical business rule has a corresponding automated test. `bin/rails test` passes with zero failures before any merge.

## Clarifications

### Session 2026-05-07

- Q: Who can access the admin quotes dashboard? → A: No authentication - dashboard is publicly accessible without login
- Q: Can a validated quote be reverted to draft? → A: No - validation is permanent; quote carries a `locked_at` timestamp (null = draft, non-null = validated/locked)
- Q: How are quotes numbered/identified? → A: Auto-incremented sequential integer, displayed as "Devis #NNN"
- Q: When does quote data persist? → A: Explicit save only - data persists on "Enregistrer et quitter" or per-line confirmation; no auto-save
- Q: How is the quotes list ordered and paginated? → A: Most recent first (creation date descending); pagination via Pagy
- Q: Where does quote editing happen? → A: Always in a modal on the same page (index); edit page loads via Turbo Frame modal, never navigates away
- Q: Data model for line items? → A: Relational - separate `items` catalog (name only) + `quote_items` join table (item_id, quantity, unit_price, vat_rate); combobox with remote search + create-if-not-exists for item selection; cascade delete quote_items when quote deleted
- Q: Admin namespace or scope? → A: No namespace - plain controllers at root; admin look via layout/DaisyUI chrome (navbar etc), no /admin prefix

## Assumptions

- Dashboard requires no authentication - any user who can reach the URL has full access.
- VAT rates are fixed at 0%, 5.5%, 10%, and 20% - no custom VAT rates needed in v1.
- Currency is Euro (€) and formatting follows French locale conventions (e.g., "2 000,00 €").
- Mobile support is out of scope for v1; the dashboard targets desktop browsers only.
- Quotes are not associated with customers or projects in v1 - standalone documents only.
- No PDF export or email sending is in scope for this feature.
- The "Enregistrer et quitter" button saves the current draft state, not just validated quotes.
