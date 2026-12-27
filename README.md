# llm-app

A small LLM API on Kubernetes, built step by step as a lab.

## Start on a fresh cluster

```bash
git clone https://github.com/vikassharma-3/llm-app.git ~/llm-app
~/llm-app/setup.sh
~/llm-app/test-postgres.sh
```

## What is where

| Path | What it does |
|---|---|
| `platform/` | Storage and metrics-server, with the lab settings patched in |
| `app/10-config.yaml` | Namespace and Postgres settings |
| `app/11-postgres-service.yaml` | Headless Service for Postgres |
| `app/12-postgres.yaml` | Postgres StatefulSet with its own disk |
| `app/20-redis.yaml` | Redis cache and its Service |
| `setup.sh` | Applies everything in order and waits until it is ready |
| `test-postgres.sh` | Kills Postgres and checks that the data survives |

Files in `app/` are applied in number order. To add a part, add a file.

## Secrets

No password is stored here. `setup.sh` creates a random one in the cluster.

## Lab only

- `--kubelet-insecure-tls` on metrics-server skips certificate checks.
- `local-path` keeps data on one node. Losing that node loses the data.
