# Split the port mappings

Remove the `ports:` block from every service in `docker-compose.yml` except `oak_proxy`, which the `proxy` agent handles. Create `docker-compose.ports.yml` with only these mappings:

| Service | Mapping |
|---------|---------|
| `oak_mysql`, `oak_prod_test_mysql` | `127.0.0.1:${OAK_MYSQL_HOST_PORT:-63306}:3306` |
| `oak_proxy` | `127.0.0.1:3000:80` |
| `oak_photos` | `127.0.0.1:3001:80` |
| `oak_production`, `oak_prod_test` | `127.0.0.1:3002:3000` |
| `oak_app` | `127.0.0.1:3010:3000` |
| `oak_fe` | `127.0.0.1:3020:8080` |
| `oak_prod_navi` | `127.0.0.1:3100:3000` |

Quote each mapping. Start the file with a comment explaining that Compose does not load it automatically, how to pass both files, that tests use only the base file, and that services sharing a host port cannot run together. The file must not be named `docker-compose.override.yml`.

## Files to Change

- `docker-compose.yml` — remove the `ports:` blocks.
- `docker-compose.ports.yml` — new file.
