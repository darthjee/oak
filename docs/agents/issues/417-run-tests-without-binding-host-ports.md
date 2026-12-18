# Issue: Run tests without binding host ports

## Description

A host port can only be bound once. `docker-compose.yml` publishes ports directly on its services, so running Oak's tests also binds host ports through the services they depend on. If another project's containers (or a local MySQL) already hold one of those ports, Oak's tests fail to start, and vice versa.

## Problem
- `make tests` runs `oak_tests`, whose link to `oak_mysql` publishes `0.0.0.0:$OAK_MYSQL_PORT:3306`.
- `.claude/scripts/check_backend.sh` runs RSpec and RuboCop through `docker-compose exec oak_app`, so it needs the dev stack up, which also binds `3010` (app) and `3001` (photos).
- `OAK_MYSQL_PORT` has two meanings: the host port in the compose file, and the port Rails connects to inside the network. `oak_app` and `oak_sidekiq` override it to `3306`, but `oak_tests` and `oak_root` do not, so a custom host port in `.env` makes them connect to the wrong port.
- `DEV_OAK_MYSQL_PORT` is in `.env.dev.sample`, but `docker-compose.yml` does not use it.
- `oak_tests` has `bin/tests.sh` as its command, but `source/bin/tests.sh` does not exist.

## Expected Behavior
- Running backend, frontend or proxy tests and checks binds no host port, so they run alongside any other project's containers.
- Running tests never recreates, restarts or writes to the dev database.
- Host ports are published only when asked for, through `make dev-up`, `make dev` or `make setup`.

## Solution
Use the same pattern as Majora, Ward, Vega, Citadel and Pet-lovers.

### Port mappings

- Remove every `ports:` from `docker-compose.yml`, including the production-like services. Containers reach each other over the Compose network by service name or link alias plus the container port.
- Add an opt-in `docker-compose.ports.yml` holding only the port mappings. Host port numbers stay the same, but bind to `127.0.0.1` instead of `0.0.0.0`:

  | Service | Mapping |
  |---------|---------|
  | `oak_mysql`, `oak_prod_test_mysql` | `127.0.0.1:${OAK_MYSQL_HOST_PORT:-63306}:3306` |
  | `oak_proxy` | `127.0.0.1:3000:80` |
  | `oak_photos` | `127.0.0.1:3001:80` |
  | `oak_production`, `oak_prod_test` | `127.0.0.1:3002:3000` |
  | `oak_app` | `127.0.0.1:3010:3000` |
  | `oak_fe` | `127.0.0.1:3020:8080` |
  | `oak_prod_navi` | `127.0.0.1:3100:3000` |

- Document in the file header that it must be requested explicitly, and that services sharing a host port cannot run together (already true today).
- Makefile: `dev-up`, `dev` and `setup` use both files. `tests` uses the base file only. `setup` is currently defined twice; keep only the second definition (`bin/setup.sh`), the one Make already uses.

### Dedicated test database

- Add `oak_mysql_test`: `mysql:9.3.0`, data on `tmpfs`, no volume, no `env_file`, no host port.
- `oak_tests` links to `oak_mysql_test` instead of `oak_mysql`, and sets its `OAK_MYSQL_*` connection variables explicitly (port `3306`), so `.env` values cannot leak in. It keeps the `oak_redis` link, which publishes no port.
- Create `source/bin/tests.sh`: wait for the database, load the schema (as CI does), then run RSpec, passing on any arguments.

### Variables

- `OAK_MYSQL_PORT` is only the in-network port, always `3306`. Also set it on `oak_root`.
- `OAK_MYSQL_HOST_PORT` is the host port, replacing the unused `DEV_OAK_MYSQL_PORT` in `.env.dev.sample`, with the same value (`63306`).

### Backend checks

`check_backend.sh` stops depending on the dev stack: RSpec through `docker-compose run --rm oak_tests bin/tests.sh`, and RuboCop through `docker-compose run --rm --no-deps oak_tests bundle exec rubocop`. Frontend and proxy checks already bind no host port and stay as they are.

### Documentation

Update `README.md`, `AGENTS.md`, `docs/agents/frontend/dev-workflow.md`, `docs/agents/contributing/git-workflow.md`, `docs/agents/folder-structure.md` and `.claude/agents/backend.md`: new commands, the new file, and `make dev-up` wherever a plain `docker-compose up` is meant to expose ports. Also correct `.env.example` to `.env.dev.sample` where those files mention it.

### Ownership

- `architect`: `docker-compose.yml`, `docker-compose.ports.yml`, `Makefile`, `.env.dev.sample`, `.claude/` and docs.
- `proxy`: the `oak_proxy` entries in both compose files.
- `backend`: `source/bin/tests.sh`.

## Out of scope

- CircleCI, which does not use Compose.
- Changing host port numbers, or resolving existing overlaps between services that share one.
- Running two checkouts of Oak at once: fixed `container_name` values still collide.

## Alternatives considered

- **Configurable or random host ports in the base file**: tests would still bind ports they do not need.
- **`docker-compose.override.yml`**: loaded automatically, so tests would bind the ports again.
- **Compose profiles**: they enable whole services, not individual port mappings.
- **Keeping `oak_mysql` for tests**: if the dev stack is up with its ports, a test run using only the base file sees a different configuration and recreates the container, restarting the dev database and dropping its host port. Reproduced with Docker Compose 2.40.0.

## Edge cases

- Tests running while the dev stack is up must not recreate, restart or write to `oak_mysql`.
- The test database starts empty whenever its container is recreated or restarted, so `bin/tests.sh` always loads the schema.
- Running `docker-compose up` or `run oak_app` with only the base file while the dev stack is up still recreates dev containers without ports. The docs should point to the `make` targets.

## Backward compatibility

- A plain `docker-compose up` no longer publishes ports; use `make dev-up`.
- Services are no longer reachable from other devices on the network.
- Existing `.env` files keep working: the compose file sets the in-network port. Only a custom host port other than `63306` must be moved to `OAK_MYSQL_HOST_PORT`.

## Testing strategy

- `docker-compose config` shows no published port; with both files it shows the mappings above.
- With another process holding the MySQL host port, `3001` and `3010`, `check_backend.sh` passes.
- With the dev stack up, running the tests leaves the `oak_mysql` container ID and its host port unchanged.
- `make dev-up` serves the app at `http://localhost:3000`, with photos from `3001`, and MySQL is reachable on `127.0.0.1:63306`.
- The tests pass with `OAK_MYSQL_PORT=63306` in `.env`.

## Performance and security

- `tmpfs` avoids disk writes for test data, at the cost of memory and a MySQL start on the first run.
- Binding to `127.0.0.1` stops exposing MySQL, with its default root password, to the local network.
