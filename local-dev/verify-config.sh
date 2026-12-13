#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
# This placeholder is for static Compose validation only. No container is created.
PG_DEV_PASSWORD=STATIC_VALIDATION_ONLY docker compose -p wayamba-ui04 -f local-dev/compose.yaml config --quiet
test "$(find prisma/migrations -mindepth 2 -maxdepth 2 -name migration.sql | wc -l)" -eq 12
echo "PASS Compose syntax and 12 tracked migration files (not applied)"
