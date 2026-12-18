#!/usr/bin/bash
set -euo pipefail

bin/wait_for_db.sh
bundle exec rake db:test:prepare
bundle exec rspec "$@"
