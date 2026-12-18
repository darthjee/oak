# Update the documentation

Use `make dev-up` wherever a plain `docker-compose up` was meant to expose ports, and the `oak_tests` commands for RSpec and RuboCop. Change `.env.example` to `.env.dev.sample` where these files mention it.

## Files to Change

- `README.md` — commands, `make tests` (then `bin/tests.sh` inside the shell), port variables, and a short section on the two compose files.
- `AGENTS.md` — start, test and RuboCop commands, and the bootstrap rule.
- `docs/agents/frontend/dev-workflow.md` — `make dev-up`, and both compose files for running `oak_fe` alone with its port.
- `docs/agents/contributing/git-workflow.md` — local commands for the `test` and `checks` jobs, and the note on `exec` versus `run --rm` below the table.
- `docs/agents/folder-structure.md` — add `docker-compose.ports.yml`.
- `.claude/agents/backend.md` — test and RuboCop commands.
- `.claude/agents/architect.md` — add `docker-compose.ports.yml` and its ownership.
- `.claude/agents/proxy.md` — the `oak_proxy` entry in `docker-compose.ports.yml` is also in its scope.
