# Isolate the test database

- Add `oak_mysql_test`: `mysql:9.3.0`, `container_name: oak_mysql_test`, `MYSQL_ROOT_PASSWORD: oak`, `MYSQL_DATABASE: oak_test`, and `/var/lib/mysql` on `tmpfs`. No volume, `env_file` or port.
- In `oak_tests`, replace the inherited `links` with `oak_mysql_test:mysql` and `oak_redis:redis`, and set the environment listed in the shared contracts. `environment` wins over the `.env` file.
- Set `links: []` on `base_build`. `oak_tests` depends on it, and its inherited link to `oak_mysql` would otherwise start, or recreate, the dev database on every test run.
- Add `OAK_MYSQL_PORT=3306` to the environment of `oak_root`.

Comment in the file why the test database is separate and why `base_build` drops its links.

## Files to Change

- `docker-compose.yml` — `oak_mysql_test`, `oak_tests`, `base_build` and `oak_root`.
