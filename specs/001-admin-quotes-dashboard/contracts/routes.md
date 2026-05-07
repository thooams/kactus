# HTTP Route Contracts: Admin Quotes Dashboard

**Date**: 2026-05-07 | **Branch**: `001-admin-quotes-dashboard`

## Routes

```ruby
# config/routes.rb
root "quotes#index"

resources :quotes do
  member do
    patch :lock  # validate quote (sets locked_at)
  end
  resources :quote_items, only: [:create, :edit, :update, :destroy]
end

resources :items, only: [:index, :create]  # combobox remote search + create-if-not-exists
```

## Endpoint Reference

### Quotes

| Method | Path | Controller#Action | Response | Description |
|--------|------|-------------------|----------|-------------|
| GET | `/quotes` | `quotes#index` | HTML | Paginated list (most recent first) + navbar + empty modal frame |
| GET | `/quotes/new` | `quotes#new` | Turbo Frame `modal` | New quote form in modal |
| POST | `/quotes` | `quotes#create` | Turbo Stream | Create quote; open edit modal |
| GET | `/quotes/:id/edit` | `quotes#edit` | Turbo Frame `modal` | Edit quote (title + items table) in modal |
| PATCH | `/quotes/:id` | `quotes#update` | Turbo Stream | Update quote name; refresh quote row |
| DELETE | `/quotes/:id` | `quotes#destroy` | Turbo Stream | Delete quote + items; remove row |
| PATCH | `/quotes/:id/lock` | `quotes#lock` | Turbo Stream | Set locked_at; update status badge; hide edit controls |

### Quote Items (nested under quotes)

| Method | Path | Controller#Action | Response | Description |
|--------|------|-------------------|----------|-------------|
| POST | `/quotes/:quote_id/quote_items` | `quote_items#create` | Turbo Stream | Add line item; update items table + summary |
| GET | `/quotes/:quote_id/quote_items/:id/edit` | `quote_items#edit` | Turbo Frame `quote_item_#{id}` | Inline edit form for row |
| PATCH | `/quotes/:quote_id/quote_items/:id` | `quote_items#update` | Turbo Frame + Stream | Save line item; update row + summary |
| DELETE | `/quotes/:quote_id/quote_items/:id` | `quote_items#destroy` | Turbo Stream | Remove row; update summary |

### Items (catalog - combobox)

| Method | Path | Controller#Action | Response | Description |
|--------|------|-------------------|----------|-------------|
| GET | `/items?q={term}` | `items#index` | HTML (combobox options) | Remote search items by name |
| POST | `/items` | `items#create` | JSON `{id, name}` | Create item if not exists; return id to combobox |

## Turbo Stream Targets

| Trigger | Stream action | Target ID | Content |
|---------|--------------|-----------|---------|
| `quotes#create` | replace | `modal` | Edit modal for new quote |
| `quotes#create` | prepend | `quotes-list` | New quote row |
| `quotes#update` | replace | `quote_#{id}` | Updated quote row |
| `quotes#destroy` | remove | `quote_#{id}` | Remove quote row |
| `quotes#lock` | replace | `quote_#{id}` | Row with "Validé" badge |
| `quote_items#create` | replace | `new-quote-item-row` | Reset empty add-item form |
| `quote_items#create` | append | `quote-items-tbody` | New item row |
| `quote_items#create` | replace | `quote-#{id}-summary` | Updated grand totals |
| `quote_items#update` | replace | `quote_item_#{id}` | Updated item row (Turbo Frame) |
| `quote_items#update` | replace | `quote-#{id}-summary` | Updated grand totals |
| `quote_items#destroy` | remove | `quote_item_#{id}` | Remove row |
| `quote_items#destroy` | replace | `quote-#{id}-summary` | Updated grand totals |

## Parameters

### `quotes#create` / `quotes#update`
```
quote[name]   string, required
```

### `quote_items#create` / `quote_items#update`
```
quote_item[item_id]     integer, required (FK to items)
quote_item[quantity]    integer, required, > 0
quote_item[unit_price]  decimal, required, > 0
quote_item[vat_rate]    decimal, required, one of [0.0, 5.5, 10.0, 20.0]
```

### `items#create`
```
item[name]   string, required, unique (case-insensitive)
```

## Modal Pattern

`quotes/index.html.haml` includes `turbo_frame_tag "modal"` (hidden, empty). Edit/new links carry `data-turbo-frame: "modal"`. Controller actions wrap responses in `turbo_frame_tag "modal"`. DaisyUI `modal` CSS provides overlay. "← Quitter" clears the frame.
