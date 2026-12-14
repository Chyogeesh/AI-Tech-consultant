# EVALS

**Only measured numbers appear below. Everything else is PENDING.** Run the commands, paste real results, and do not submit PENDING rows.

## Actually run (build sandbox: no API key, no access to the real help center)
| Check | Result |
|---|---|
| Task 1 pytest (resume, failure isolation, incremental update, removal, idempotency, abstain/escalate/expert flow) | 9 passed |
| Task 2 vitest (autonomy rule, never-autonomous categories, duplicate-send block, knowledge-down, learning/rollback) + `tsc --noEmit` | 11 passed, 0 type errors |
| Task 3 pytest (extraction, vague flagging, chunking, feasibility, follow-up diff, approval gate) | 6 passed |
| Smoke test: Task 2 and Task 3 calling a live Task 1 API | worked |
| Task 2 rule classifier on `data/emails.json` | dev 39/40, holdout 10/10, 0 unsafe drafts with knowledge down |

**Caveat:** the same author wrote the 50 emails and the regex rules, so this accuracy is optimistic. The brief tests unseen emails. Write your own holdout emails.

## PENDING (you must run)
| Task | Needed | Command |
|---|---|---|
| 1 | >= 20 cases on the real ingested help center, >= 2 models | write `evaluation/cases.jsonl`, run `python -m evaluation.run_evals --cases evaluation/cases.jsonl --model-label sonnet` with `PRICE_IN_PER_M`/`PRICE_OUT_PER_M` set |
| 2 | Claude vs rules, 2 models, edit rate | `npm run eval -- --model claude-haiku-4-5`, then another model |
| 3 | >= 20 cases: extraction coverage, change detection, estimate error vs your own human estimates | not scripted yet |

Result columns: `task, case_id, model, expected, actual, passed, latency_ms, cost_usd, failure_reason`. Keep failed rows.
