# AI-Tech-consultant
# AI Tech Consultant

Three connected services. Tasks 2 and 3 call Task 1 **only over its HTTP API**.

| Task | Folder | Language | Port |
|---|---|---|---|
| 1 Knowledge Brain (crawl, images, RAG, escalation) | `task1-knowledge-brain` | Python/FastAPI | 8001 |
| 2 Inbox Agent (classify, draft, review, 20-in-a-row rule) | `task2-inbox-agent` | TypeScript (strict) | 8002 |
| 3 Meeting to Scope (requirements, estimate, proposal, change report) | `task3-meeting-to-scope` | Python/FastAPI | 8003 |

## Prerequisites
Python 3.11+, Node 20+. `ANTHROPIC_API_KEY` is optional: without it everything runs in a clearly labelled fallback mode (extractive answers, rule-based classification, heuristic extraction).

## Run (one command)
```bash
cp .env.example .env      # add ANTHROPIC_API_KEY and a real contact in KB_USER_AGENT
./run.sh
curl -X POST 'http://localhost:8001/ingestion/run?limit=20'   # start with 20 pages, then remove the limit
```
Open `:8001` (chat), `:8002` (inbox review), `:8003` (scope builder).

## Tests
```bash
(cd task1-knowledge-brain && python -m pytest -q)
(cd task2-inbox-agent && npm test && npm run typecheck)
(cd task3-meeting-to-scope && python -m pytest -q)
```
Evals: see `EVALS.md`.

## Notes
- Email sending and proposal sending are **simulated** (outbox / status change).
- State lives in SQLite/JSON files, so deploy backends on a long-running host (Render, Railway, Fly), not serverless Vercel/Netlify functions.
