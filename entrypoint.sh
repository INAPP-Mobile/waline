#!/bin/sh
# Waline entrypoint for Railway.
# - Seeds the SQLite database on the volume on first boot only
#   (upstream expects you to download assets/waline.sqlite by hand;
#   without it every query fails with "no such table").
# - Derives SITE_URL from the live public domain when unset, so
#   notification links and the dashboard point at this deployment.
# - Execs the ThinkJS server on Railway's injected $PORT (ThinkJS
#   takes the port as a CLI argument; the stock image fixes 8360).
set -e
cd /app

mkdir -p /data
if [ ! -f /data/waline.sqlite ]; then
  cp /seed/waline.sqlite /data/waline.sqlite
  echo "Seeded empty Waline SQLite database at /data/waline.sqlite"
fi

if [ -n "$RAILWAY_PUBLIC_DOMAIN" ] && [ -z "$SITE_URL" ]; then
  export SITE_URL="https://$RAILWAY_PUBLIC_DOMAIN"
fi

exec node vanilla.js "${PORT:-8360}"
