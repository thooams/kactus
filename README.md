# Kactus

## Local Development Setup

### Prerequisites

- Ruby 3.4.5 (install via [rbenv](https://github.com/rbenv/rbenv) or [asdf](https://asdf-vm.com/))
- Bundler (`gem install bundler`)

### Getting Started

**1. Install dependencies**

```bash
bundle install
```

**2. Set up the database (create, migrate, and seed)**

```bash
bin/rails db:setup
```

This creates the database, runs all migrations, and loads the seed data.

**3. Start the dev server**

```bash
bin/dev
```

This starts both the Puma web server and the Tailwind CSS watcher via Foreman. The app will be available at `http://localhost:3000`.

---

### Useful Commands

| Command | Description |
|---|---|
| `bin/setup` | Full first-time setup (gems, DB, server check) |
| `bin/dev` | Start dev server (Puma + Tailwind watcher) |
| `bin/rails db:seed:replant` | Clear and reseed the database |
| `bin/rails test` | Run the full test suite |
| `bin/ci` | Run the full CI suite (lint, security, tests, seeds) |

---


### Tests
  ┌────────────────────────────────────────────┬───────┐
  │                    File                    │ Tests │
  ├────────────────────────────────────────────┼───────┤
  │ controllers/items_controller_test.rb       │ 6     │
  ├────────────────────────────────────────────┼───────┤
  │ controllers/quote_items_controller_test.rb │ 6     │
  ├────────────────────────────────────────────┼───────┤
  │ controllers/quotes_controller_test.rb      │ 15    │
  ├────────────────────────────────────────────┼───────┤
  │ models/item_test.rb                        │ 3     │
  ├────────────────────────────────────────────┼───────┤
  │ models/quote_item_test.rb                  │ 12    │
  ├────────────────────────────────────────────┼───────┤
  │ models/quote_test.rb                       │ 8     │
  ├────────────────────────────────────────────┼───────┤
  │ Total                                      │ 50    │
  └────────────────────────────────────────────┴───────┘

  3 models, 3 controllers. 50 runs, 0 failures.

## Personal Notes

### Gems Used

- `brakeman` - static security analysis
- `bullet` - N+1 query detection
- `factory_bot` / `factory_bot_rails` - test factories
- `haml` - HTML template engine
- `pagy` - pagination
- `rubocop` / `rubocop-rails-omakase` - code style enforcement
- `simple_form` - form builder
- `tailwindcss-rails` - utility-first CSS
- `overcommit` - Git hook manager

### Bootstrap Command

```sh
rails new -c tailwind
```

### Design Decisions

- **SQLite3** is the right call in 2026. Avoid PostgreSQL until complex queries are actually needed.
- The AI constitution file lives at `.specify/memory/constitution.md`.
- Specs, plans, and tasks live under `specs/`.
- The DB must remain swappable: no locks, triggers, stored procedures, or DB-level constraints. All business logic and validations belong in models only.
- **DaisyUI** keeps CSS readable and avoids reinventing components.
- No CSS or JS build step: modern JS via importmap, CSS via Tailwind with nested CSS support is sufficient.
- Removed "Save and close" in favor of "Close" since all added items are persisted immediately.

### CI Gates

| Gate | Status |
|---|---|
| rubocop | PASS |
| brakeman | PASS |
| bundler-audit | PASS |
| importmap audit | PASS |
| rails test (50 runs) | PASS |
| db:seed:replant | PASS |

### Future Improvements

- I18n support
- Pundit for authorization policies
- Authentication support
- Caching could be introduced later with Solid Cache.
- VAT can be created inline when adding a quote item.
