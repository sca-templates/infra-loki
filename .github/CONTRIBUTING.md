# Contributing to infra-loki

> Log aggregation — Promtail ships sibling container logs into Loki; Grafana queries them with LogQL. Docs-as-code: all changes land through a PR with review.

## Ground rules

- **English only** — notes, commits, and PR descriptions are written in English.
- **No secrets in the repo** — this stack needs none locally; `.env` is gitignored anyway. Never commit tokens or passwords.
- **Docs-as-code** — every change goes through a pull request and is reviewed.

## Repository layout

```text
compose.yml                          Loki + Promtail (host network)
loki/loki-config.yaml                Dev store config: TSDB v13, retention
loki/datasource-provisioning.yaml    Grafana datasource contract (reference copy)
promtail/promtail-config.yml         docker_sd discovery + relabeling
Makefile                             help | setup | up | all | validate | down | stop | restart | logs | ps | clean
scripts/validate.sh                  Readiness + LogQL API + shipping pipeline
.env.example                         Non-secret defaults
.github/                             CI, PR template, dependabot, markdown link-check config
```

## Changing the stack

1. Edit `loki/loki-config.yaml` (store) or `promtail/promtail-config.yml` (shipping).
2. `make restart` to apply.
3. Run `make validate` — the `{job="docker"}` query must succeed.
4. Update the README "Configuration model" section if invariants change; production config lives in `infra-kubernetes`.

## Contribution flow

1. Branch off `main`: `git checkout -b feat/<topic>`.
2. Create or edit the files following the conventions above.
3. Run the checks (see Tooling).
4. Open a PR and fill the checklist from the template.

## Definition of done

- [ ] Content is in English.
- [ ] Config invariants hold (unauthenticated dev store, TSDB v13, retention set, docker discovery, datasource uid `loki`).
- [ ] No secrets or tokens are committed (`.env` stays gitignored).
- [ ] `bash -n scripts/*.sh` and `shellcheck scripts/*.sh` pass.
- [ ] `docker compose -f compose.yml config --quiet` passes.
- [ ] `make validate` passes locally.
- [ ] `markdownlint` and link check pass (CI runs them too).
- [ ] `README.md` is updated when the stack, ports or commands change.

## Tooling

```sh
# Validate (needs the stack running)
make validate

# Lint markdown
npx --yes markdownlint-cli2 README.md AGENTS.md CLAUDE.md .github/PULL_REQUEST_TEMPLATE.md .github/CONTRIBUTING.md docs/**/*.md .claude/skills/**/SKILL.md .opencode/command/*.md

# Check links in a single file (config lives in .github/)
npx --yes markdown-link-check -c .github/markdown-link-check.json <file>
```

## License

This repository is licensed under the MIT License (see [LICENSE](../LICENSE)).
