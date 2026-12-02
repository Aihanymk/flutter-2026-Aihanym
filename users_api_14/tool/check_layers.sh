#!/usr/bin/env bash
# The layer rule: dependencies point down — screens → models → repositories → world.
# Prints the offending files. Prints NOTHING (and exits 0) when the rule holds.
# Run before every commit:  bash tool/check_layers.sh

cd "$(dirname "$0")/.." || exit 2

# 1. Only core/api and *_repository.dart may talk HTTP.
http_leaks=$(grep -rl "package:http" lib/ | grep -v -e core/api -e _repository.dart)

# 2. Models, repositories and core/api never import Material (no UI below screens).
ui_leaks=$(grep -rl "package:flutter/material" lib/ | grep -e _model.dart -e _repository.dart -e core/api)

# 3. Build-time configuration is read in one place only.
env_leaks=$(grep -rl "fromEnvironment" lib/ | grep -v core/env.dart)

status=0
[ -n "$http_leaks" ] && { echo "$http_leaks"; status=1; }
[ -n "$ui_leaks" ] && { echo "$ui_leaks"; status=1; }
[ -n "$env_leaks" ] && { echo "$env_leaks"; status=1; }
exit $status
