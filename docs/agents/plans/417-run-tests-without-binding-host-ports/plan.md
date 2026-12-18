# Plan: Run tests without binding host ports

Issue: [417-run-tests-without-binding-host-ports.md](../../issues/417-run-tests-without-binding-host-ports.md)

## Overview

Move every host port mapping out of `docker-compose.yml` into an opt-in `docker-compose.ports.yml`, and give the backend tests their own in-memory MySQL. Tests and checks then bind no host port and never touch the dev database. The broken dev image build is fixed too, because the tests cannot run on a fresh image without it.

## Agents involved

- [architect](architect.md)
- [backend](backend.md)
- [proxy](proxy.md)

## Shared contracts

- **Test script**: `source/bin/tests.sh` (backend), executable, run from `/home/app/app`. Waits for the database, resets the test schema, then runs `bundle exec rspec "$@"` and returns its exit code. Called by `oak_tests` and `check_backend.sh` (architect).
- **Test container environment** (architect provides, backend relies on): `RAILS_ENV=test`, `OAK_MYSQL_HOST=mysql`, `OAK_MYSQL_PORT=3306`, `OAK_MYSQL_USER=root`, `OAK_MYSQL_PASSWORD=oak`, `OAK_MYSQL_NAME=oak` (Rails appends `_test`). `mysql` is the link alias of `oak_mysql_test`.
- **Compose files**: `proxy` only removes the `ports:` block of `oak_proxy` from `docker-compose.yml`. `architect` makes every other change there and creates `docker-compose.ports.yml`, including the `oak_proxy` entry `127.0.0.1:3000:80`.
