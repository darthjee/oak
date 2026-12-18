# Backend Plan: Run tests without binding host ports

Main plan: [plan.md](plan.md)

## Shared contracts

- Produces `source/bin/tests.sh`, executable, run from `/home/app/app`: waits for the database, resets the test schema, runs `bundle exec rspec "$@"` and returns its exit code.
- Relies on the `oak_tests` container providing `RAILS_ENV=test` and the `OAK_MYSQL_*` variables pointing at a disposable MySQL.

## Implementation Steps

### Step 1 — Create the test script

Create `source/bin/tests.sh` (mode `100755`, like its siblings), stopping at the first failure:

```bash
#!/usr/bin/bash
set -euo pipefail

bin/wait_for_db.sh
bundle exec rake db:test:prepare
bundle exec rspec "$@"
```

Use `db:test:prepare`, not `db:schema:load`. The test database outlives a single run while its container is up, and a second `db:schema:load` fails with `Cannot drop table 'categories' referenced by a foreign key constraint`. This was reproduced while planning. `db:test:prepare` recreates the database first and worked on an already loaded one.

## Files to Change

- `source/bin/tests.sh` — new script.

## CI Checks

- `source`: `docker-compose run --rm oak_tests bin/tests.sh` (CI job: `test`)
- `source`: `docker-compose run --rm --no-deps oak_tests bundle exec rubocop` (CI job: `checks`)

## Notes

- Verify it on a fresh `oak_mysql_test` container, then twice in a row, then with an argument (e.g. `bin/tests.sh spec/models`). The first-run case was not tried with `db:test:prepare` while planning.
- The commands above need the architect's compose and Dockerfile changes.
- CircleCI keeps `db:schema:load`: its database is always new.
