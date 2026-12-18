# Update commands and variables

- **Makefile**: add a variable holding `docker-compose -f docker-compose.yml -f docker-compose.ports.yml`, and use it in `dev`, `dev-up` and `setup`. Keep `tests` on the base file, with `--rm`. Remove the first `setup` definition, which Make already ignores, and keep the one that depends on `.env` and runs `bin/setup.sh`.
- **`check_backend.sh`**: run `docker-compose run --rm oak_tests bin/tests.sh`, then `docker-compose run --rm --no-deps oak_tests bundle exec rubocop`.
- **`prod_shell.sh`**: use both compose files in `run_docker` and `up_docker`; otherwise `up` no longer exposes port `3002`.
- **`.env.dev.sample`**: replace `DEV_OAK_MYSQL_PORT` with `OAK_MYSQL_HOST_PORT=63306`, and comment that `OAK_MYSQL_PORT` is the in-network port and must stay `3306`.

Do not edit the local `.env`: it is not tracked, and it keeps working.

## Files to Change

- `Makefile` — compose variable, targets and duplicate `setup`.
- `.claude/scripts/check_backend.sh` — run in `oak_tests`.
- `scripts/prod_shell.sh` — use both compose files.
- `.env.dev.sample` — MySQL port variables.
