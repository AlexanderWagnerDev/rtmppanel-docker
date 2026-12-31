#!/bin/sh
set -e

if [ -z "$SECRET_KEY" ]; then
  echo "ERROR: SECRET_KEY must be set to a stable random value. It is used to encrypt stored stream keys." >&2
  exit 1
fi

mkdir -p "$(dirname "${PANEL_DB_PATH:-/data/panel.db}")"

# One worker serves several requests at once with threads. The panel's own
# worker also keeps slow or silent clients away from them.
WORKER_CLASS=gthread
if [ -f /app/panel_worker.py ]; then
  WORKER_CLASS=panel_worker.PanelWorker
fi

exec gunicorn --bind 0.0.0.0:8000 --workers "${GUNICORN_WORKERS:-1}" \
  --worker-class "$WORKER_CLASS" --threads 4 --timeout 450 app:app
