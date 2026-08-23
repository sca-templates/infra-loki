# Loki

Log aggregation: Promtail ships every sibling container's logs into Loki; Grafana queries them with LogQL. Part of the observability tier next to [infra-prometheus](https://github.com/sca-templates/infra-prometheus) (metrics) and [infra-tempo](https://github.com/sca-templates/infra-tempo) (traces).

> **Status: local dev stack.** Production is declared in [infra-kubernetes](https://github.com/sca-templates/infra-kubernetes).

## Stack

| Container | Image | Host port | Purpose |
| --- | --- | --- | --- |
| loki | `grafana/loki:3.2.1` | 3100 LogQL API | Single-binary log store |
| promtail | `grafana/promtail:3.2.1` | 9080 (loopback) | Discovers containers via docker.sock and ships logs |

Both services use host network mode (telemetry-tier convention): Loki binds `0.0.0.0:3100` so siblings can query; Promtail reaches it on loopback and reads container logs read-only (`docker.sock`, `/var/lib/docker/containers`). No credentials — a telemetry store holds nothing secret locally.

## Quick start

```sh
make all        # setup + up + validate
```

```sh
curl -s http://127.0.0.1:3100/ready    # → ready
curl -s --get http://127.0.0.1:3100/loki/api/v1/query \
     --data-urlencode 'query={job="docker"}' | head   # → shipped streams
```

Every container on the host is labeled `container=<name>` / `project=<compose-project>`; explore it in [infra-grafana](https://github.com/sca-templates/infra-grafana) — datasource uid **`loki`**, URL `http://localhost:3100`. The provisioning contract (including trace-id linking to Tempo) lives in [`loki/datasource-provisioning.yaml`](loki/datasource-provisioning.yaml).

## Commands

`make help`

| Target | Description |
| --- | --- |
| `make setup` | Create `.env` from example (no secrets needed) |
| `make all` | `setup` + `up` + `validate` |
| `make up` / `make down` | Start / stop and remove |
| `make validate` | Readiness, LogQL API, shipping pipeline |
| `make restart` / `stop` | Restart / stop without removing |
| `make logs` / `ps` / `clean` | Logs, status, cleanup (+ volumes) |

## Configuration model

- [`loki/loki-config.yaml`](loki/loki-config.yaml) — single binary: TSDB schema v13, filesystem storage, 7-day retention enforced by the compactor.
- [`promtail/promtail-config.yml`](promtail/promtail-config.yml) — docker service discovery (only compose-labeled containers), relabels container name/stream/project.
- Standard ports declared once here: Loki `3100`, Promtail UI loopback-only `9080`.

## Validation & CI

- `make validate`: both containers healthy, `/ready`, labels API, a `{job="docker"}` query succeeding (proof the shipping pipeline works end-to-end).
- CI (`.github/workflows/validate.yml`): compose config, config invariants (TSDB v13, retention, docker_sd), `.env.example` completeness, markdownlint + link check.

## Troubleshooting

- **No logs appearing**: confirm source containers are running with a compose project label; check `docker logs promtail` for permission errors on `docker.sock`.
- **Container unhealthy after upgrade**: incompatible TSDB volume — `make clean && make up` (dev data is disposable).
- **Disk growth**: dev retention is 7d; adjust `retention_period` in `loki-config.yaml`.
- **Duplicate streams**: two promtail instances would double-push — only this stack should run one.

## Connections

- [infra-tempo](https://github.com/sca-templates/infra-tempo) — traces correlated with logs via trace_id derived field.
- [infra-prometheus](https://github.com/sca-templates/infra-prometheus) — metrics side of the triad.
- [infra-grafana](https://github.com/sca-templates/infra-grafana) — LogQL UI; consumes this stack as datasource uid `loki`.
- All Compose siblings — their stdout/stderr is what Promtail ships.
- [infra-kubernetes](https://github.com/sca-templates/infra-kubernetes) — declares the production backend.

## License

MIT — see [LICENSE](LICENSE).
