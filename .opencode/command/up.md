---
description: Start the Loki log stack (compose up) and confirm readiness.
agent: build
---

# Up

Run `make up` from the repo root and confirm the store is ready
(`curl http://127.0.0.1:3100/ready` must print `ready`); Promtail starts
after Loki is healthy.
