#!/usr/bin/env bash
# Saves a row, kills the Postgres pod, and checks that the row is still there.
set -euo pipefail
NS=llm-app
pg() { kubectl -n $NS exec postgres-0 -- psql -U llm -d llm -tAc "$1"; }
ready() {
  for _ in $(seq 60); do
    kubectl -n $NS exec postgres-0 -- pg_isready -h 127.0.0.1 -U llm -d llm >/dev/null 2>&1 && return 0
    sleep 2
  done
  echo "FAIL: Postgres is not ready"; exit 1
}
ready
pg "create table if not exists t(msg text);"
pg "insert into t select 'i survived' where not exists (select 1 from t);"
kubectl -n $NS delete pod postgres-0
ready
got=$(pg "select msg from t limit 1;")
if [[ $got == "i survived" ]]; then echo "PASS: $got"; else echo "FAIL: got '$got'"; exit 1; fi
