# Architect Plan: Run tests without binding host ports

Main plan: [plan.md](plan.md)

## Shared contracts

- `backend` produces `source/bin/tests.sh` (waits for the database, resets the schema, runs RSpec with any arguments).
- `oak_tests` must provide `RAILS_ENV=test`, `OAK_MYSQL_HOST=mysql`, `OAK_MYSQL_PORT=3306`, `OAK_MYSQL_USER=root`, `OAK_MYSQL_PASSWORD=oak` and `OAK_MYSQL_NAME=oak`, with `mysql` as the link alias of `oak_mysql_test`.
- `proxy` removes the `ports:` block of `oak_proxy` from `docker-compose.yml`. Everything else in both compose files is done here.

## Steps

- [01 — Fix the dev image build](architect/01-fix-dev-image-build.md)
- [02 — Split the port mappings](architect/02-split-port-mappings.md)
- [03 — Isolate the test database](architect/03-isolate-test-database.md)
- [04 — Update commands and variables](architect/04-update-commands-and-variables.md)
- [05 — Update the documentation](architect/05-update-documentation.md)

## CI Checks

No CI job uses Compose. Verify locally:

- `docker-compose config | grep published` prints nothing; with both files it lists every mapping, all on `127.0.0.1`.
- `docker-compose build base_build` succeeds.
- `.claude/scripts/check_backend.sh` passes with the dev stack down and host ports `63306`, `3001` and `3010` held by other processes.
- With `make dev-up` running, `check_backend.sh` leaves the `oak_mysql` container ID and host port unchanged.
- With the dev stack down, `check_backend.sh` does not start `oak_mysql`.
- `make dev-up` serves `http://localhost:3000`, photos load from `3001`, and MySQL answers on `127.0.0.1:63306`.

## Notes

- Planning tried an equivalent test setup in a throwaway Compose project: all 1011 specs and RuboCop passed, with no host port bound.
- A local `darthjee/oak` image built before the Ruby 3.4.12 bump fails with `RubyVersionMismatch`. Run `docker-compose build base_build` first.
- The Dockerfile fix and `scripts/prod_shell.sh` are not in the issue. Both were found while planning and are needed for this change to work.
