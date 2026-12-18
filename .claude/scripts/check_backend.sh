#!/usr/bin/env bash
set -euo pipefail
set -x

docker-compose run --rm oak_tests bin/tests.sh
docker-compose run --rm --no-deps oak_tests bundle exec rubocop
