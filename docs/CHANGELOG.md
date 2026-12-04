# Changelog

SPEC rule 3: every change made after `data/cases_locked.pl` was generated is listed here with its reason, and all experiments are rerun afterwards. Changes made during development on the dev set are recorded in `ENGINEERING_DICTIONARY.md` §8 (8.17–8.19 were found on the dev set) and in `docs/TEST_LOG.md`.

| Date | Change | Reason | Affects scores? | Rerun |
|---|---|---|---|---|
| 2026-12-04 | Locked set generated (300 cases, seed 91517, gen-1.0); SHA-256 stored in `VERSION` | Milestone M5 | — | — |
| 2026-12-04 | `src/explain.pl` imports `defaults` | The first `run_all` stopped with `explain:default_rule/2` unknown: the explanation printer had found `default_rule/2` through module `user` when run from `main.pl`, which `run_all` does not load. No rule, threshold, weight or reasoning predicate changed | No: explanation text only | Full `run_all` |
