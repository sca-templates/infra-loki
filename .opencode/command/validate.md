---
description: Run the full Loki validation suite (readiness, LogQL API, shipping).
agent: build
---

# Validate

Run `make validate` from the repo root and report the result.
`validate.sh` checks both containers' health, Loki readiness, the LogQL API
and that Promtail is actually shipping `{job="docker"}` streams. If a check
fails, isolate it with the individual curls in the `loki-lifecycle` skill and
fix it, then re-run.
