# DESIGN

## The problem, in my words
Code is cheap now. A small software company still loses time on three things: finding product answers, replying to customers, and turning vague meetings into scoped, priced work. I built one shared knowledge service and two apps that depend on it, so one fix to knowledge improves both.

## Architecture
```
 Brilliant Directories sitemap
            | polite crawl, daily diff
            v
   [Task 1 Knowledge Brain] <---- expert answers (escalation queue)
        POST /query -> answer + sources + status
        ^                       ^
        | HTTP only             | HTTP only
 [Task 2 Inbox Agent]    [Task 3 Meeting to Scope]
  classify > draft >      analyst > feasibility > scope/estimate/
  human review > learn    proposal > change report > human approval
```

## Task 1
- **Crawler**: sitemap -> manifest table. Diff gives new/changed/unchanged/removed/retry. Concurrency 2, 1 s delay, exponential backoff, no retry on 4xx, robots.txt honoured, per-page checkpoint. One failing page never stops the run; a restart retries only failed/pending pages.
- **Images**: each image becomes a chunk tied to its section heading and nearby text. With an API key, a Claude vision model describes it (told to say "unclear", not guess). Without a key only alt text + context is stored, and the chunk says so.
- **Storage**: SQLite, for one-command setup. Vectors are float32 blobs, brute-force search (fine for hundreds of articles).
- **Retrieval**: cosine + keyword hybrid. **The embedding is a local hashed bag-of-words, not a neural model.** It is a free fallback; swap `retrieval/embeddings.py` for a real model and compare on evals.
- **Answering**: Claude gets numbered evidence (marked untrusted) and returns JSON `{answerable, answer, used}`. Below a score floor, or if Claude says no, the API returns `insufficient_evidence` and opens an escalation. `top_score` is a retrieval score, not a calibrated probability.
- **Expert answers** are stored as a separate `expert` record, searchable immediately; a review step is a next step.
- **Freshness**: `POST /ingestion/run` or `KB_DAILY_REFRESH=1`. Unchanged pages are skipped; removed pages are deactivated.

## Task 2
- Strict TypeScript; zod schemas for the knowledge response, classification and draft.
- Only `how_to` and `troubleshooting` can ever become autonomous. Refunds, complaints, quotes and project requests always need a human, even after 20 unchanged drafts, because docs cannot authorise money or commitments.
- **"Same kind"** = same category. **"Without changing"** = final text equals the draft after lowercase/whitespace normalisation. Drafts that needed attention (missing evidence, risk not low) never build the streak.
- 20 in a row makes a category *eligible*; a human switches it on. Any edit/reject resets the streak; flagging an auto-sent message disables the category at once.
- Learning: reviewer edits create a **versioned rule set** (length/apology heuristics) injected into the drafting prompt; rollback is one call. Re-run evals before keeping a version.
- If Task 1 is down, the draft says so and makes no product claims.

## Task 3
- Roles: Analyst (chunked extraction with line evidence), Feasibility (Task 1 over HTTP), Estimator (low/likely/high), Scope + Proposal (deterministic templates so documents match the data), human approver.
- No answer from Task 1 becomes `needs_clarification`, never "not supported".
- Follow-ups are compared with the **approved baseline**, never an unapproved draft. Output: added, modified, removed, carried over, out-of-scope (needs separate quote), changed deadline/budget.
- Approval is enforced in code: blocking issues stop approval; only `approved` versions can be `sent`.

## Dropped
Real email transport, PDF export, auth, reranker, neural embeddings, model routing by cost, review queue for expert answers.

## What breaks
- Without an API key, extraction/classification are regex heuristics: they miss implied requirements and can match a follow-up to the wrong baseline item. The change report exists so a human catches that.
- Feasibility class is inferred from keywords in Claude's answer: a hint, not proof.
- Hour estimates come from keyword profiles, not past projects. Calibrate against human estimates.
- JSON-file state in Tasks 2 and 3 is unsafe for multiple writers.
- Hashed embeddings are weaker on paraphrased questions.
