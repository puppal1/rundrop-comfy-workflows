#!/usr/bin/env bash
# created: 2026-12-06T09:45:00-08:00
# updated: 2026-12-06T09:56:00-08:00 — Jupyter /lab fix + labeled connect sheet
# Pre-start for template 50qjva6kfr: HF check, connect sheet, pack panel :8675, Jupyter
set -euo pipefail

POD_ID="${RUNPOD_POD_ID:-<podId>}"
COMFY_USER="${COMFYUI_USERNAME:-admin}"
COMFY_PASS="${COMFYUI_PASSWORD:-wamu}"
JUPYTER="${JUPYTER_PASSWORD:-wamu}"
CODE_PW="${PASSWORD:-wamu}"
RAW_BASE="${PACK_RAW_BASE:-https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main}"

echo "[connect] === cheat-sheet (pod id private to spinner) ==="
echo "[connect] 8188 ComfyUI     https://${POD_ID}-8188.proxy.runpod.net/login  user=${COMFY_USER} pass=${COMFY_PASS}"
echo "[connect] 8888 JupyterLab  https://${POD_ID}-8888.proxy.runpod.net  token=${JUPYTER}"
echo "[connect] 9000 Code-Server https://${POD_ID}-9000.proxy.runpod.net  password=${CODE_PW}"
echo "[connect] 8675 Pack panel  https://${POD_ID}-8675.proxy.runpod.net/  healthz=/healthz"
echo "[connect] (console may show unlabeled 'HTTP Service' — map by port above)"
echo "[connect] ==="

# Fail loud if Flux gated pull will need HF and token missing
# updated: 2026-12-06T09:45:00-08:00
if [[ -z "${HF_TOKEN:-}" ]]; then
  echo "[boot] ERROR: HF_TOKEN is empty. Flux.1 Dev (ae.safetensors / flux1-dev-fp8) needs a Hugging Face token." >&2
  echo "[boot] Fix: set Runpod secret HF_TOKEN on the template/pod, then restart." >&2
  exit 1
fi
echo "[boot] HF_TOKEN present (value not printed)"

# Hard fail if ComfyUI tree is gone (volume at /workspace OR pre-start mkdir /workspace/ComfyUI)
# updated: 2026-12-06T09:57:00-08:00
# updated: 2026-12-06T11:25:00-08:00 — also cred-seed footgun (never mkdir /workspace/ComfyUI pre-start)
# Image: /ComfyUI → /workspace/ComfyUI. Container disk stays on /workspace.
# Network/global volume must be /mnt only. Attaching it at /workspace wipes Comfy.
if [[ ! -f /ComfyUI/main.py ]] && [[ ! -f /workspace/ComfyUI/main.py ]]; then
  echo "[boot] ERROR: ComfyUI main.py missing." >&2
  echo "[boot] ERROR: Causes: (1) global/network vol mounted at /workspace — remount /mnt; (2) wrapper mkdir /workspace/ComfyUI before /start.sh — seed only /ComfyUI/login." >&2
  echo "[boot] ERROR: Container disk (200GB) correctly uses /workspace; only the NETWORK volume uses /mnt." >&2
  exit 1
fi

port_up() {
  # updated: 2026-12-06T09:56:00-08:00
  local p="$1"
  if command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | grep -q ":${p} "
  else
    return 1
  fi
}

start_jupyter() {
  # updated: 2026-12-06T09:56:00-08:00
  # updated: 2026-12-06T11:37:00-08:00 — match wamuStudio boot.sh (ls250824 image has NO jupyter)
  # BUG: Runpod helper `jupyter-lab lab` → cwd /lab → dies. Never pass trailing "lab".
  # Image ls250824/run-comfyui-wan2 does not ship jupyterlab — pip install if missing.
  if port_up 8888; then
    echo "[boot] Jupyter already listening :8888"
    return 0
  fi
  pkill -f 'jupyter-lab lab' 2>/dev/null || true
  sleep 1

  if ! command -v jupyter-lab >/dev/null 2>&1 && ! command -v jupyter >/dev/null 2>&1; then
    echo "[boot] jupyterlab missing in image — pip install --break-system-packages"
    pip3 install --break-system-packages -q jupyterlab || {
      echo "[boot] WARN: jupyterlab install failed — :8888 stays Initializing"
      return 1
    }
  fi

  # Same as wamuStudio: root_dir=/workspace (container disk), token=JUPYTER_PASSWORD
  local root="/workspace"
  if command -v jupyter-lab >/dev/null 2>&1; then
    nohup jupyter-lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root \
      --ServerApp.token="${JUPYTER}" \
      --ServerApp.password="" \
      --ServerApp.root_dir="${root}" \
      >/tmp/jupyter.log 2>&1 &
    echo "[boot] Jupyter Lab :8888 pid=$! (wamuStudio sequence; token=JUPYTER_PASSWORD)"
  elif command -v jupyter >/dev/null 2>&1; then
    nohup jupyter lab --ip=0.0.0.0 --port=8888 --no-browser --allow-root \
      --ServerApp.token="${JUPYTER}" \
      --ServerApp.password="" \
      --ServerApp.root_dir="${root}" \
      >/tmp/jupyter.log 2>&1 &
    echo "[boot] Jupyter Lab :8888 pid=$! (jupyter lab; token=JUPYTER_PASSWORD)"
  else
    echo "[boot] WARN: jupyter still missing — :8888 will stay Initializing"
    return 1
  fi
}

# Start Jupyter BEFORE /start.sh (wamuStudio sequencing) so Connect :8888 is Ready
# updated: 2026-12-06T09:56:00-08:00
# updated: 2026-12-06T11:37:00-08:00
start_jupyter || true

mkdir -p /tmp/svi-flux-pack
if ! curl -fsSL "${RAW_BASE}/pod/sidecar.py" -o /tmp/svi-flux-pack/sidecar.py; then
  echo "[boot] WARN: could not download pack sidecar — continuing without :8675"
  exit 0
fi

if port_up 8675; then
  echo "[boot] pack panel already on :8675"
else
  nohup python3 /tmp/svi-flux-pack/sidecar.py >/tmp/svi-flux-pack/sidecar.log 2>&1 &
  echo "[boot] pack panel :8675 pid=$! log=/tmp/svi-flux-pack/sidecar.log"
fi
