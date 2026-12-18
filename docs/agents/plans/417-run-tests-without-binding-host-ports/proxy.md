# Proxy Plan: Run tests without binding host ports

Main plan: [plan.md](plan.md)

## Shared contracts

- The `architect` creates `docker-compose.ports.yml`, including `oak_proxy` mapped to `127.0.0.1:3000:80`. Do not create or edit that file.

## Implementation Steps

### Step 1 — Remove the proxy's host port from the base file

Delete the `ports:` block (`0.0.0.0:3000:80`) from the `oak_proxy` service. Change nothing else: the proxy reaches the app and frontend through its `backend` and `frontend` links. `extension_tests` publishes no port and stays as it is.

## Files to Change

- `docker-compose.yml` — remove the `ports:` block of `oak_proxy` only.

## Notes

- The `architect` edits other services in the same file at the same time: make a targeted edit, never rewrite the file.
- Verify with `docker compose run --rm extension_tests`.
