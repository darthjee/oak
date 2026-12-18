# Folder Structure

Top-level directory layout of the repository and the role of each folder, down to the first level inside `source/`, `frontend/`, `dockerfiles/`, `docker_volumes/`, and `docs/agents/`.

## Project Root

| Directory / File | Description |
|-----------------|-------------|
| `source/` | Main Rails application source code. |
| `frontend/` | React + Vite SPA front-end, served via the Tent proxy. See [frontend/index.md](frontend/index.md). |
| `dockerfiles/` | Dockerfiles for each service image (development, production, CI). |
| `docker_volumes/` | Persistent Docker volume mount points (database data, proxy cache/config, compiled front-end assets). |
| `dev_public_files/` | Public static assets (images, photos, snaps) mounted into the app container during development. |
| `prod_public_files/` | Public static assets for production, including favicons and a conversion script. |
| `tests_public_files/` | Public static assets mounted during test runs. |
| `scripts/` | Utility and deployment shell scripts (`deploy.sh`, `prod_shell.sh`, `render.sh`). |
| `docs/` | Project documentation, including agent instructions and architecture notes. |
| `proxy/` | Tent reverse proxy configuration (`config.yml`, `navi_config.yaml`). |
| `.circleci/` | CircleCI pipeline configuration. |
| `.github/` | GitHub PR/commit message templates and Copilot instructions (points to `AGENTS.md`). |
| `.claude/` | Claude Code agent definitions, helper scripts, and configuration for this project. |
| `docker-compose.yml` | Docker Compose orchestration for all services. Publishes no host port. |
| `docker-compose.ports.yml` | Opt-in host port mappings (bound to `127.0.0.1`), loaded by `make dev-up`, `make dev` and `make setup`. Not loaded by tests. |
| `Makefile` | Developer workflow shortcuts (`make setup`, `make dev`, `make tests`, etc.). |
| `README.md` | Project overview and development setup instructions. |
| `AGENTS.md` | Shared instructions for AI coding agents (Claude, Copilot). |
| `CLAUDE.md` | Points to `AGENTS.md` for Claude Code. |
| `LICENSE` | Project license. |

## `source/`

| Subdirectory | Description |
|--------------|-------------|
| `app/` | Rails application code: models, controllers, views, decorators, builders, and jobs. |
| `config/` | Rails configuration (routes, environments, initializers). |
| `db/` | Database migrations, schema, and seeds. |
| `lib/` | Custom library modules not part of the core app. |
| `spec/` | RSpec test suite. |
| `bin/` | Rails binstubs and server/sidekiq startup scripts. |
| `public/` | Compiled and static public assets served directly. |

## `frontend/`

| Subdirectory | Description |
|--------------|-------------|
| `assets/` | React/Vite source: JS components, controllers, helpers, utils, and CSS/SCSS. |
| `spec/` | Jasmine tests, mirroring the `assets/` source structure. |
| `index.html` | SPA entry HTML, loaded by Vite. |

## `dockerfiles/`

| Subdirectory | Description |
|--------------|-------------|
| `oak/` | Development app image. |
| `oak-base/` | Base image shared by development images. |
| `production_oak/` | Production app image. |
| `production_oak-base/` | Base image shared by production images. |
| `circleci_oak-base/` | Base image used by CircleCI for CI runs. |

## `docker_volumes/`

| Subdirectory | Description |
|--------------|-------------|
| `mysql_data/` | Persistent MySQL data directory. |
| `proxy_cache/` | Cache storage for the darthjee/tent proxy. |
| `proxy_configuration/` | Configuration files for the darthjee/tent proxy. See [HOW_TO_USE_DARTHJEE-TENT.md](external/HOW_TO_USE_DARTHJEE-TENT.md) for configuration reference. |

## `docs/agents/`

| Subdirectory | Description |
|--------------|-------------|
| `external/` | Reference docs for external tools and gems this project depends on (e.g. Darthjee-Tent, Navi, Azeroth, Jace, Sinclair). Standing convention: any future usage-guide doc for a third-party tool or gem belongs here, keeping it separate from this project's own architecture/process docs. |
| `specs/` | Temporary, Epic-scoped feature specs, one entry file plus one topic folder per feature. See [specs.md](specs.md). |
| `plans/` | Implementation plans for ongoing or upcoming features, one subfolder per issue. |
| `issues/` | Detailed specs for open issues. |
