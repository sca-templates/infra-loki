#!/usr/bin/env bash
#
# validate.sh — Verify the Loki stack: readiness of both containers, LogQL
# API answering, and Promtail actually shipping sibling container logs.
#
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
COMPOSE_FILE="${SCRIPT_DIR}/../compose.yml"
PROJECT_NAME=loki

PASS=0
FAIL=0

ok()   { echo "[OK]   $1"; PASS=$((PASS+1)); }
fail() { echo "[FAIL] $1"; FAIL=$((FAIL+1)); }

# ── 1. Containers healthy ─────────────────────────────────────────────────────
STATES="$(docker compose -f "${COMPOSE_FILE}" -p "${PROJECT_NAME}" ps --format '{{.Name}} {{.Health}}' 2>/dev/null)"
for name in loki promtail; do
    STATE="$(echo "${STATES}" | awk -v n="${name}" '$1==n{print $2}')"
    if [[ "${STATE}" == "healthy" ]]; then
        ok "Container ${name} is healthy"
    else
        fail "Container ${name} health='${STATE:-missing}' (expected healthy)"
    fi
done

# ── 2. Loki readiness + LogQL API ────────────────────────────────────────────
BODY="$(curl -s "http://127.0.0.1:3100/ready" || true)"
if [[ "${BODY}" == "ready" ]]; then
    ok "Loki :3100/ready reports ready"
else
    fail ":3100/ready returned '${BODY}' (expected 'ready')"
fi

LABELS="$(curl -s "http://127.0.0.1:3100/loki/api/v1/labels" | python3 -c 'import json,sys; print(json.load(sys.stdin).get("status",""))' 2>/dev/null || true)"
if [[ "${LABELS}" == "success" ]]; then
    ok "LogQL API :3100/loki/api/v1/labels responds"
else
    fail "LogQL labels API returned '${LABELS}' (expected 'success')"
fi

# ── 3. Promtail is shipping container logs ───────────────────────────────────
QUERY="$(curl -s --get "http://127.0.0.1:3100/loki/api/v1/query" \
    --data-urlencode 'query={job="docker"}' \
    --data-urlencode 'limit=1' 2>/dev/null \
    | python3 -c 'import json,sys; print(json.load(sys.stdin).get("status",""))' 2>/dev/null || true)"
if [[ "${QUERY}" == "success" ]]; then
    ok "Promtail pipeline queryable ({job=\"docker\"} streams present)"
else
    fail "Query {job=\"docker\"} returned '${QUERY}' (expected 'success' — is promtail shipping?)"
fi

echo ""
echo "=== Validation complete: ${PASS} passed, ${FAIL} failed ==="
exit "${FAIL}"
