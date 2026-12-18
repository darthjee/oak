#!/bin/bash

source "scripts/render.sh"

IMAGE="$RENDER_SERVICE_NAME"_production

# docker-compose.ports.yml publishes the host ports (e.g. 3002 for the production container).
COMPOSE="docker-compose -f docker-compose.yml -f docker-compose.ports.yml"

function run() {
  SERVICE_ID=$(service_id)

  setup_env "$SERVICE_ID"
  clean_env & run_docker
}

function run_docker() {
  $COMPOSE run "$IMAGE" /bin/bash
}

function up() {
  SERVICE_ID=$(service_id)

  setup_env "$SERVICE_ID"
  clean_env & up_docker
}

function up_docker() {
  $COMPOSE up "$IMAGE"
}

function clean_env() {
  sleep 10
  echo "" > .env.production
}

function setup_env() {
  get_env_vars "$1" | \
    jq 'map([.key, .value] | join("=")) | .[]' | \
    sed -e 's/^ *"//g' -e 's/" *$//g'  > .env.production
}

ACTION=$1

case "$ACTION" in
  "run")
    run
    ;;
  "up")
    up
    ;;
  *)
    "$ACTION"
    ;;
esac
