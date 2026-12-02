# CLAUDE.md

@AGENTS.md

## Claude Code specific notes

- Always run commands via `docker compose run --rm app ...` (never with the host Ruby). Run specs with `docker compose run --rm test [rspec args]`.
- After changes, run `bin/rubocop -a`, `bin/brakeman --no-pager`, and the relevant specs.
