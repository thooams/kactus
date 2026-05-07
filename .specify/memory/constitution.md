<!--
SYNC IMPACT REPORT
==================
Version change: none (initial) → 1.0.0
Modified principles: N/A (initial ratification)
Added sections: Core Principles (I–V), Technology Constraints, Development Workflow, Governance
Removed sections: N/A
Templates requiring updates:
  ✅ plan-template.md — Constitution Check section references this constitution's gates
  ✅ spec-template.md — no constitution-specific references, compatible as-is
  ✅ tasks-template.md — no constitution-specific references, compatible as-is
Follow-up TODOs: none — all placeholders resolved
-->

# Kactus Constitution

## Core Principles

### I. Rails Conventions First

All code MUST follow idiomatic Rails patterns. Custom abstractions are only permitted when
Rails provides no built-in equivalent. Code MUST be readable to any Rails developer without
project-specific onboarding.

- Prefer Rails DSL over hand-rolled solutions (callbacks, concerns, scopes, helpers)
- No service-object layers unless business logic is genuinely complex and untestable in models
- Standard MVC structure MUST be preserved; no unconventional directory layouts

### II. Solid Ecosystem — No External Services

All infrastructure MUST be database-backed via the Solid stack. No external services are permitted.

- Background jobs MUST use Solid Queue (not Sidekiq, Resque, or Delayed Job)
- Caching MUST use Solid Cache (not Redis or Memcached)
- WebSockets MUST use Solid Cable (not Anycable or external brokers)
- No external queues, pub/sub systems, or in-memory stores

### III. SQLite Everywhere + Database Portability

SQLite is the database in all environments: development, test, and production.

- No PostgreSQL- or MySQL-specific SQL, migrations, or extensions
- Schema MUST remain SQLite-compatible at all times
- No external database services in any environment
- Indexes MUST be added via Rails migrations when queries filter, sort, or join on a column
- No database-level locks, triggers, stored procedures, or constraints beyond NOT NULL and foreign keys
- All business logic and validations MUST live in models — the DB layer MUST remain swappable

### IV. Hotwire-First Frontend (No Node Bundler)

UI behavior MUST be implemented via Hotwire before any custom JavaScript is considered.

- Turbo Drive, Turbo Frames, and Turbo Streams MUST be used for navigation and partial updates
- Stimulus MUST be used for JS interactivity; no frontend framework (React, Vue, etc.)
- JavaScript dependencies MUST be managed via importmap only — no npm, yarn, webpack, or vite
- Views MUST use HAML; forms MUST use Simple Form; pagination MUST use Pagy
- **DaisyUI MUST be used for all UI components** — raw Tailwind utility classes are only permitted when no daisyUI equivalent exists; never reinvent what daisyUI provides
- Minimal JavaScript: Prefer Turbo over Stimulus
- **Composition**: Small, focused controllers
- **Data Attributes**: Stimulus targets via data attributes
- **Form Submission**: Fetch with CSRF tokens
- **Page Updates**: Turbo Streams or full refresh via `Turbo.visit()`
- **HTML Generation**: **ALWAYS use Rails partials** instead of creating HTML in JavaScript


### V. CI Gates (NON-NEGOTIABLE)

`bin/ci` MUST pass before any branch is merged. No exceptions.

Gates (in order):
1. `bin/rubocop` — Omakase style, zero offenses
2. `bin/brakeman --quiet` — zero warnings
3. `bin/bundler-audit` — zero vulnerabilities
4. `bin/importmap audit` — zero vulnerabilities
5. `bin/rails test` — full test suite green
6. `bin/rails db:seed:replant` — seeds MUST execute without error

## Technology Constraints

- **Ruby**: 3.4.5 (pinned in `.ruby-version`)
- **Rails**: 8.1.x
- **Database**: SQLite 2.1+ (all environments)
- **Asset pipeline**: Propshaft (not Sprockets)
- **CSS**: Tailwind CSS (compiled via `bin/dev` watcher)
- **Template engine**: HAML via haml-rails
- **Deployment**: Kamal (Docker); health check endpoint at `/up`
- **No Node.js runtime** in any environment


## Frontend Stack

- **CSS**: Tailwind CSS 4.2 with watch mode — utility classes only as last resort
- **UI Components**: daisyUI 5 — MUST be the first choice for any UI element (buttons, forms, modals, alerts, badges, etc.)
- **JavaScript**: ImportMap ESM (no Node build step)
- **Templates**: HAML (preferred over ERB)
- **Forms**: Simple Form
- **Icons**: Iconify integration

## Commands

```bash
bin/dev                      # Start dev server (Puma + Tailwind watch via Foreman)
bin/setup                    # First-time setup: gems, DB, server
bin/ci                       # Full CI suite: lint, security, tests, seeds
```

**Testing:**
```bash
bin/rails test                              # All tests
bin/rails test test/models/foo_test.rb     # Single file
bin/rails test test/models/foo_test.rb:10  # Single test at line
bin/rails test:system                      # Selenium system tests
```

**Linting & security:**
```bash
bin/rubocop                  # Ruby lint (Omakase style)
bin/brakeman --quiet         # Static security analysis
bin/bundler-audit            # Gem vulnerability check
bin/importmap audit          # JS dependency audit
```

**Database:**
```bash
bin/rails db:prepare         # Create + migrate
bin/rails db:seed:replant    # Clear + reseed
```

**Key config files:**
- `config/ci.rb` - defines the CI pipeline steps (run by `bin/ci`)
- `config/puma.rb` - server config
- `Procfile.dev` - dev processes (web + css watch)
- `.rubocop.yml` - extends `rubocop-rails-omakase`

## Development Workflow

- Feature branches MUST be created from `main`
- Commit messages MUST follow Conventional Commits format (`type(scope): subject`)
- `bin/dev` starts the full dev stack (Puma + Tailwind watcher via Foreman)
- `bin/setup` MUST succeed on a fresh clone before any feature work begins
- Database schema changes MUST include a migration; direct schema edits are forbidden

## Governance

This constitution supersedes all other practices and guidelines in this repository.

- All plan Constitution Check gates are derived from Principle V (CI Gates)
- Amendments require: updated version line, rationale in commit message, `LAST_AMENDED_DATE` updated
- Versioning rules:
  - MAJOR: principle removal or redefinition that breaks existing practices
  - MINOR: new principle or material guidance added
  - PATCH: clarification, wording, or formatting only
- All PRs must verify compliance with Principle V before merge

**Version**: 1.2.0 | **Ratified**: 2026-05-07 | **Last Amended**: 2026-05-07
