---
name: loki-lifecycle
description: Start, stop and troubleshoot the Loki log stack. Use when the user asks to make up/down/stop/restart, check log shipping (Promtail), LogQL queries or retention, or fix an unhealthy Loki/Promtail container.
---

# Loki lifecycle

- `make up` — start Loki + Promtail
- `make all` — `setup` + `up` + `validate`
- `make validate` — readiness, LogQL API, shipping pipeline
- `make down` — stop and remove containers
- `make stop` / `make restart` — stop without removing / down + up
- `make ps` — container status
- `make logs` — follow logs
- `make clean` — `down -v` + remove `.env`

## Health checks

- `curl http://127.0.0.1:3100/ready` — must print `ready`
- `curl -s http://127.0.0.1:3100/loki/api/v1/labels` — API alive
- `curl -s --get http://127.0.0.1:3100/loki/api/v1/query --data-urlencode 'query={job="docker"}'` — streams shipping
- `curl http://127.0.0.1:9080/ready` — promtail ready (loopback only)
- `make ps` — both containers must be `healthy`

## Troubleshooting

- No logs in Grafana: check the source containers carry a compose project
  label; then `docker logs promtail` for docker.sock permission errors.
- Unhealthy after upgrade: incompatible TSDB volume — `make clean && make up`.
- Disk growth: dev retention is 7d (`retention_period` in loki-config.yaml).
- Duplicate streams: exactly one promtail must exist on the host —
  `docker ps | grep promtail` to confirm.
