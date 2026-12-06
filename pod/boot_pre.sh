#!/usr/bin/env bash
# created: 2026-12-06T09:45:00-08:00
# updated: 2026-12-06T09:45:00-08:00
# Pre-start for template 50qjva6kfr: HF check, connect sheet, pack panel :8675
set -euo pipefail

POD_ID="${RUNPOD_POD_ID:-<podId>}"
COMFY_USER="${COMFYUI_USERNAME:-admin}"
COMFY_PASS="${COMFYUI_PASSWORD:-wamu}"
JUPYTER="${JUPYTER_PASSWORD:-wamu}"
CODE_PW="${PASSWORD:-wamu}"
RAW_BASE="${PACK_RAW_BASE:-https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main}"

echo "[connect] === cheat-sheet (pod id private to spinner) ==="
echo "[connect] Comfy   https://${POD_ID}-8188.proxy.runpod.net/login  user=${COMFY_USER} pass=${COMFY_PASS}"
echo "[connect] Jupyter https://${POD_ID}-8888.proxy.runpod.net  token=${JUPYTER}"
echo "[connect] Code    https://${POD_ID}-9000.proxy.runpod.net  password=${CODE_PW}"
echo "[connect] Pack    https://${POD_ID}-8675.proxy.runpod.net/  healthz=/healthz"
echo "[connect] ==="

# Fail loud if Flux gated pull will need HF and token missing
# updated: 2026-12-06T09:45:00-08:00
if [[ -z "${HF_TOKEN:-}" ]]; then
  echo "[boot] ERROR: HF_TOKEN is empty. Flux.1 Dev (ae.safetensors / flux1-dev-fp8) needs a Hugging Face token." >&2
  echo "[boot] Fix: set Runpod secret HF_TOKEN on the template/pod, then restart." >&2
  exit 1
fi
echo "[boot] HF_TOKEN present (value not printed)"

mkdir -p /tmp/svi-flux-pack
if ! curl -fsSL "${RAW_BASE}/pod/sidecar.py" -o /tmp/svi-flux-pack/sidecar.py; then
  echo "[boot] WARN: could not download pack sidecar — continuing without :8675"
  exit 0
fi

if ss -ltn 2>/dev/null | grep -q ':8675'; then
  echo "[boot] pack panel already on :8675"
else
  nohup python3 /tmp/svi-flux-pack/sidecar.py >/tmp/svi-flux-pack/sidecar.log 2>&1 &
  echo "[boot] pack panel :8675 pid=$! log=/tmp/svi-flux-pack/sidecar.log"
fi
