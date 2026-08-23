# Loki — Architecture

> Log store of the observability triad: Promtail ships every sibling container's logs; Grafana queries with LogQL. Metrics live in infra-prometheus, traces in infra-tempo.

## Overview

Two host-network containers ([compose.yml](../compose.yml)): `loki` (single
binary, binds `0.0.0.0:3100`) and `promtail` (loopback UI `:9080`). Promtail
discovers containers through a read-only docker socket and tails their JSON
logs from `/var/lib/docker/containers`; it pushes to Loki on loopback.
Logs persist in named volumes with 7-day retention enforced by the compactor.

## Data flow

```mermaid
flowchart LR
  C["All Compose siblings<br/>(stdout/stderr)"]
  P["Promtail<br/>docker_sd + relabel"]
  L["Loki :3100"]
  G["Grafana :3000"]

  C -- "container logs" --> P
  P -- "push" --> L
  G -- "LogQL queries" --> L
```

- Every stream is labeled `container=<name>`, `stream=<out|err>` and
  `project=<compose-project>` — the query surface for dashboards and drills.
- The datasource contract (uid **`loki`**, URL `http://localhost:3100`,
  trace-id derived field linking to Tempo uid `tempo`) is documented in
  [loki/datasource-provisioning.yaml](../loki/datasource-provisioning.yaml).

## Storage model

- Schema v13 / TSDB index, filesystem object store under the `loki-data`
  volume (dev).
- `retention_period: 168h` + `retention_enabled: true`: old data is actually
  deleted, not just hidden.
- Dev runs unauthenticated (`auth_enabled: false`) — the port binds on the
  trusted LAN like the rest of the telemetry tier; production hardening lives
  in [infra-kubernetes](https://github.com/sca-templates/infra-kubernetes).

## Correlation with traces

Log lines carrying `"trace_id": "<id>"` get a derived field that jumps
straight to the matching trace in [infra-tempo](https://github.com/sca-templates/infra-tempo)
— logs-to-traces navigation inside one Grafana screen.

## Related

- [README.md](../README.md) — commands, lifecycle and troubleshooting.
- Vault note: [04-infrastructure/loki.md (sca-docs)](https://github.com/sca-templates/sca-docs/blob/main/04-infrastructure/loki.md).
