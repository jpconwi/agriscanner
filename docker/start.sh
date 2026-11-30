#!/usr/bin/env bash
# Container entrypoint. Deliberately does NOT run migrations: run them once, by hand, against Neon's DIRECT
# connection (see README). Destructive or schema-changing commands never run automatically on startup.
set -euo pipefail

PORT="${PORT:-10000}"
sed -ri "s/Listen 80/Listen ${PORT}/" /etc/apache2/ports.conf
sed -ri "s/<VirtualHost \*:80>/<VirtualHost *:${PORT}>/" /etc/apache2/sites-available/000-default.conf

# Caching config is safe and fast. It reads env vars at container start.
php artisan config:cache
php artisan route:cache || true
php artisan view:cache

# Opt-in, one-off: set RUN_REFERENCE_SEED=true in Render, deploy once, then remove it. The seeder is idempotent but
# rewrites the symptom/treatment rows of the starter library, so leave it off normally. A failure never blocks startup.
if [ "${RUN_REFERENCE_SEED:-}" = "true" ]; then
  php artisan db:seed --class=ReferenceSeeder --force || echo "ReferenceSeeder failed (continuing)"
fi

exec apache2-foreground
