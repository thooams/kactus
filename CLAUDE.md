# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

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

## Architecture

Rails 8.1 app using the **Solid ecosystem** (all database-backed, no Redis):
- **Solid Queue** - background jobs
- **Solid Cache** - caching layer
- **Solid Cable** - WebSocket/ActionCable

**Frontend stack:** Hotwire (Turbo + Stimulus) + Tailwind CSS + Propshaft + importmap (no Node bundler). Views use HAML. Forms use Simple Form. Pagination via Pagy.

**Database:** SQLite in all environments including production.

**Deployment:** Kamal (Docker). `config/deploy.yml` defines the deployment. Health check at `/up`.

**Key config files:**
- `config/ci.rb` - defines the CI pipeline steps (run by `bin/ci`)
- `config/puma.rb` - server config
- `Procfile.dev` - dev processes (web + css watch)
- `.rubocop.yml` - extends `rubocop-rails-omakase`

<!-- SPECKIT START -->
For additional context about technologies to be used, project structure,
shell commands, and other important information, read the current plan
<!-- SPECKIT END -->
