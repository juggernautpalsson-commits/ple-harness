#!/usr/bin/env bash
# PLE smoke run — run INSIDE Codespace (4-core/16GB) or any Docker host.
# Prereqs: local.env beside this script with GEMINI_API_KEY + HF_TOKEN (never commit).
set -euo pipefail
export PATH="$HOME/.local/bin:$PATH"
cd "$(dirname "$0")"
[ -f local.env ] || { echo "MISSING local.env (GEMINI_API_KEY, HF_TOKEN)"; exit 1; }
docker info >/dev/null || { echo "Docker daemon not up"; exit 1; }
free -h; df -h .; nproc
# ple-study = google-research/ple clone; harness = entry repo root copy
[ -d ple-study ] || git clone --depth 1 https://github.com/google-research/ple ple-study
cd ple-study
uv run python -m kit validate ../harness/ || true
# dev model switch (RULES switch rule): edit ../harness/submission.yaml
# model_api: gemini/gemini-3.8-flash  BEFORE this run; switch back after.
uv run python eval/run.py ../harness/ --env-file ../local.env --trials 1 \
  --tasks wind-diaphragm-shear,solar-supplemental-review,lv-cable-sizing
echo "DONE — copy runs/ + harness/artifacts/ out before deleting the codespace"
