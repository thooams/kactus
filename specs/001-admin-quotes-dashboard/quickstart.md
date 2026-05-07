# Quickstart: Admin Quotes Dashboard

**Date**: 2026-05-07 | **Branch**: `001-admin-quotes-dashboard`

## Prerequisites

```bash
bin/setup       # Install gems, create/migrate DB, seed
bin/dev         # Start Puma + Tailwind watcher
```

## Access

Navigate to `http://localhost:3000` (root redirects to `/admin/quotes`).

No login required.

## Key Workflows

### Create a quote
1. Click "Nouveau devis" on the index page
2. Enter a quote name, submit
3. Add line items via the "+ Ajouter un article" row at the bottom
4. Click the yellow checkmark to confirm each line
5. Click "Enregistrer et quitter" to return to the list

### Edit a quote
1. Click the pencil icon on any quote row from the list
2. Click the pencil icon on any line item row to edit inline
3. Modify fields - totals update live in the edit row
4. Click yellow checkmark to confirm line changes
5. Click "Enregistrer et quitter" to save and exit

### Validate a quote
1. Open a draft quote (edit page)
2. Click "Valider le devis" (yellow button, bottom right)
3. Quote status changes to "Validé" badge; all edit controls hidden

### Delete a quote
1. From the list, click the trash icon on any quote row
2. Confirm in the DaisyUI modal

## Running Tests

```bash
bin/rails test                                      # All tests
bin/rails test test/models/quote_test.rb            # Quote model
bin/rails test test/models/quote_item_test.rb       # QuoteItem model
bin/rails test test/controllers/admin/              # Admin controllers
```

## CI

```bash
bin/ci   # Full suite: rubocop, brakeman, bundler-audit, importmap audit, rails test, db:seed:replant
```

## Design Reference

- Status badge "En cours d'édition": DaisyUI `badge badge-soft` with lavender/purple color
- Status badge "Validé": DaisyUI `badge badge-success`
- Table header row: light purple background (`bg-purple-50` or DaisyUI equivalent)
- Primary CTA buttons ("Valider le devis", "Enregistrer et quitter"): DaisyUI `btn` with yellow/gold (`btn-warning`)
- Per-row edit button: DaisyUI `btn btn-sm btn-ghost` with pencil Iconify icon, orange color
- Per-row delete button: DaisyUI `btn btn-sm btn-ghost` with trash Iconify icon, orange color
- Confirm line item button: DaisyUI `btn btn-sm btn-warning` with checkmark icon
- Add article button: DaisyUI `btn btn-outline` centered in dashed border container

## Stimulus Controller: `quote-totals`

Attached to the inline edit form row. Listens to `input` events on `quantity`, `unit_price`, `vat_rate` targets. Outputs to `total-ht` and `total-ttc` display targets. Formats numbers as French locale currency.

```javascript
// Targets: quantity, unitPrice, vatRate, totalHt, totalTtc
// Action: input -> quote-totals#calculate
// Calculation:
//   total_ht = qty * price
//   total_ttc = total_ht * (1 + vat / 100)
//   Format: Intl.NumberFormat('fr-FR', { style: 'currency', currency: 'EUR' })
```
