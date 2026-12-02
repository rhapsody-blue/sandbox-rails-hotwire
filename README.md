# sandbox-rails-hotwire

Task management application built with Ruby on Rails 8.1, Hotwire (Turbo + Stimulus), Tailwind CSS, and PostgreSQL. It has the same CRUD features and roughly the same UI as `sandbox-nextjs` and `sandbox-bun-hono-react-router`.

## Requirements

- Docker Desktop (or another Docker Compose-compatible engine)

Ruby and Node.js are not needed on the host. The app uses import maps, so there is no JavaScript build step or `node_modules`.

## Getting Started

Start the development server. `bin/setup` installs gems and the Git hooks, prepares the database, and runs Puma together with the Tailwind CSS watcher:

```sh
docker compose up
```

The application is available at <http://localhost:3002>. Inside the container Puma listens on 3000; Compose publishes it on host port 3002 so it can run next to the other sandboxes on 3000 and 3001.

Open <http://localhost:3002>. You are sent to the login page. Sign in with one of the development users from `db/seeds.rb` (local development only):

| Email address | Password |
| --- | --- |
| `alice@example.com` | `password` |
| `bob@example.com` | `password` |

Load or reload them, together with sample tasks:

```sh
docker compose run --rm app bin/rails db:seed
```

Each user sees only their own tasks. Admins see and manage every task. Grant or revoke the admin role; the change applies on the next request:

```sh
docker compose run --rm app bin/rails "users:grant_admin[alice@example.com]"
```

```sh
docker compose run --rm app bin/rails "users:revoke_admin[alice@example.com]"
```

There is no sign-up page or password reset. Create other users in the console:

```sh
docker compose run --rm app bin/rails runner 'User.create!(email_address: "carol@example.com", password: "password")'
```

After editing the `Gemfile`, install the gems and restart:

```sh
docker compose run --rm app bundle install
docker compose restart app
```

## Dev Container

Open the repository in VS Code and choose **Dev Containers: Reopen in Container**. It attaches to the `app` service (with `postgres`) and starts the development server as `docker compose up` does; the app is at <http://localhost:3002>. Inside the container, run commands directly (for example `bin/rubocop`). Run the full test suite, including system specs, from the host with `docker compose run --rm test`.

## Logs

Development and production write JSON lines to standard output, one line per request plus other log entries (SQL at the `debug` level). Follow them with:

```sh
docker compose logs -f app
```

See the Logging section of `AGENTS.md` for the fields.

## Database

PostgreSQL runs in the `postgres` service. It is published on host port 5434 for GUI clients (user `user`, password `password`).

Create a migration, then apply it:

```sh
docker compose run --rm app bin/rails generate migration AddSomethingToTasks
docker compose run --rm app bin/rails db:migrate
```

If `db:migrate` stops at `AddOwnerToTasks` ("tasks must be empty"), your database still has tasks without an owner from before authentication was added. Recreate it; this deletes all data and seeds the development users:

```sh
docker compose run --rm app bin/rails db:reset
```

Open a database console:

```sh
docker compose run --rm app bin/rails dbconsole
```

## Testing

| Layer | Location | Tooling |
| --- | --- | --- |
| Model | `spec/models/` | RSpec + FactoryBot |
| Request | `spec/requests/` | RSpec request specs |
| System (E2E) | `spec/system/` | RSpec + Capybara + headless Chromium (`selenium` service) |

Run the whole suite. The `test` service starts PostgreSQL and Selenium, prepares the test database, builds Tailwind CSS, and runs RSpec:

```sh
docker compose run --rm test
```

Arguments are passed to `rspec`, for example to run one file or one example:

```sh
docker compose run --rm test spec/system/delete_task_spec.rb
docker compose run --rm test spec/models/task_spec.rb:20
```

Screenshots of failed system specs are written to `tmp/capybara/`.

Selenium keeps running after the test run. Stop it when you are done:

```sh
docker compose stop selenium
```

## Code Quality

Run RuboCop (rubocop-rails-omakase):

```sh
docker compose run --rm app bin/rubocop
```

Fix RuboCop offenses automatically:

```sh
docker compose run --rm app bin/rubocop -a
```

A pre-commit hook (lefthook, `lefthook.yml`) runs RuboCop with autocorrect on staged Ruby files and re-stages the fixes. `docker compose up` installs it. To install it without starting the server:

```sh
docker compose run --rm --no-deps app git config core.hooksPath .githooks
```

From the host the hook runs inside the `app` container, so Docker must be running when you commit.

Run the security scanners:

```sh
docker compose run --rm app bin/brakeman --no-pager
docker compose run --rm app bin/bundler-audit
docker compose run --rm app bin/importmap audit
```

Run the whole local CI (`config/ci.rb`: style, security scans, and RSpec):

```sh
docker compose run --rm --entrypoint bin/ci test
```

## Deployment

`Dockerfile` is the production image that Rails generated. Deploy it with Kamal (`config/deploy.yml`, `.kamal/secrets`) or build and run it yourself:

```sh
docker build -t sandbox_rails_hotwire .
docker run -d -p 80:80 -e RAILS_MASTER_KEY=<value from config/master.key> sandbox_rails_hotwire
```

The container entrypoint runs `db:prepare` on boot. Production uses the PostgreSQL databases in `config/database.yml`: `primary`, plus `cache`, `queue`, and `cable` for Solid Cache, Solid Queue, and Solid Cable. `/up` is the health check endpoint.

## Environment Variables

| Variable | Description |
| --- | --- |
| `DB_HOST`, `DB_PORT`, `DB_USERNAME`, `DB_PASSWORD` | PostgreSQL connection for development and test. Docker Compose sets them |
| `SELENIUM_REMOTE_URL` | Remote Chromium for system specs. Set by the `test` service; without it a local Chrome is used |
| `RAILS_MASTER_KEY` | Decrypts `config/credentials.yml.enc` in production |
| `SANDBOX_RAILS_HOTWIRE_DATABASE_PASSWORD` | Production database password |
| `LOG_LEVEL` | Minimum log level (`debug`, `info`, `warn`, `error`, `fatal`). Defaults to `debug` in development and `info` in production (`RAILS_LOG_LEVEL` is also accepted there). Docker Compose forwards the host value, e.g. `LOG_LEVEL=info docker compose up` |
