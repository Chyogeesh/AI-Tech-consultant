#!/usr/bin/env bash
# One command: ./run.sh   (starts Task 1 :8001, Task 2 :8002, Task 3 :8003). Ctrl+C stops all.
set -euo pipefail
cd "$(dirname "$0")"
[ -f .env ] && set -a && . ./.env && set +a
pip install -q -r task1-knowledge-brain/requirements.txt
(cd task2-inbox-agent && npm install --silent)
export KB_URL="${KB_URL:-http://localhost:8001}"
trap 'kill 0' EXIT
(cd task1-knowledge-brain && uvicorn app.main:app --port 8001) &
(cd task2-inbox-agent && npx tsx src/server.ts) &
(cd task3-meeting-to-scope && uvicorn app.main:app --port 8003) &
echo "Task1 http://localhost:8001  Task2 http://localhost:8002  Task3 http://localhost:8003"
echo "Ingest real help center:  curl -X POST 'http://localhost:8001/ingestion/run?limit=20'"
wait
