# loki — Log aggregation

## What this repo is

Log aggregation: Promtail ships every sibling container's logs into Loki; Grafana queries them with LogQL. Part of the observability tier next to [infra-prometheus](https://github.com/sca-templates/infra-prometheus) (metrics) and [infra-tempo](https://github.com/sca-templates/infra-tempo) (traces). **Local dev stack** — production is declared in [infra-kubernetes](https://github.com/sca-templates/infra-kubernetes).

## Skills

| Skill | Use for |
| --- | --- |
| [`loki-lifecycle`](.claude/skills/loki-lifecycle/SKILL.md) | up/down/restart, Promtail shipping checks, LogQL queries, retention |

## Reference

> Reference: <https://github.com/sca-templates/sca-docs>

Ecosystem conventions and infrastructure notes live there; consult them
before documenting or touching topology/ports/networks:

- `00-ecosystem/conventions.md` — repo layout, ports, naming, commit style.
- `04-infrastructure/loki.md` — canonical note for this component.

Keep the vault in sync when this repo changes.

## Commands

```sh
make help        # all targets
make all         # setup + up + validate
make validate    # readiness, LogQL API, shipping pipeline
```

## Conventions (strict)

- English only.
- Conventional commits (`feat(loki): ...`, `fix(scripts): ...`, `docs(readme): ...`).
- Docs-as-code: every change through PR + review.
- Never commit `.env`, `.secrets/` or any secret material (this stack needs none locally).
- Configs are the SSOT: edit `loki/loki-config.yaml` / `promtail/promtail-config.yml`, restart to apply.
- Run `make validate` before finishing changes that affect the stack.
