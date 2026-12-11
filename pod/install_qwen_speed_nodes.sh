#!/usr/bin/env bash
# created: 2026-12-10T21:12:00-08:00
# updated: 2026-12-10T21:14:00-08:00 — clone: skip/ff-only; never reset --hard
# Post-Comfy install for Qwen T2I speed WF: KJNodes + sageattention + T8 BlockCache.
# Latches onto the live ComfyUI tree (/workspace/ComfyUI or /ComfyUI) and that env's python.
#
# Usage (on pod):
#   bash install_qwen_speed_nodes.sh
#   INSTALL_QWEN_SPEED=1 bash …/boot_pre.sh   # boot hook
# Env:
#   INSTALL_QWEN_SPEED=0     — skip entire script
#   QWEN_SPEED_GIT_UPDATE=0  — if .git exists, leave clone untouched (default: ff-only pull)
#   SAGE_ATTN_WHEEL=url      — optional direct wheel URL if pip build fails
#   COMFY_ROOT=path          — force Comfy root
set -euo pipefail

# created: 2026-12-10T21:12:00-08:00
if [[ "${INSTALL_QWEN_SPEED:-1}" == "0" ]]; then
  echo "[qwen-speed] INSTALL_QWEN_SPEED=0 — skip"
  exit 0
fi

# created: 2026-12-10T21:12:00-08:00
resolve_comfy_root() {
  if [[ -n "${COMFY_ROOT:-}" && -f "${COMFY_ROOT}/main.py" ]]; then
    echo "$COMFY_ROOT"
    return 0
  fi
  local r
  for r in /workspace/ComfyUI /ComfyUI; do
    if [[ -f "$r/main.py" ]]; then
      echo "$r"
      return 0
    fi
  done
  return 1
}

# created: 2026-12-10T21:12:00-08:00 — prefer Comfy venv, else python that can import torch
resolve_comfy_python() {
  local root="$1"
  local c
  for c in \
    "$root/venv/bin/python" \
    "$root/.venv/bin/python" \
    /venv/bin/python \
    /workspace/venv/bin/python \
    "$(command -v python3 || true)" \
    "$(command -v python || true)"; do
    [[ -n "$c" && -x "$c" ]] || continue
    if "$c" -c "import torch" >/dev/null 2>&1; then
      echo "$c"
      return 0
    fi
  done
  # last resort: any python3
  command -v python3
}

# created: 2026-12-10T21:12:00-08:00
# updated: 2026-12-10T21:14:00-08:00 — state check: clone | ff-only | skip; never reset --hard
clone_node() {
  local url="$1"
  local dest="$2"
  local name
  name="$(basename "$dest")"

  # already a git checkout — never wipe local edits with reset --hard
  if [[ -d "$dest/.git" ]]; then
    if [[ "${QWEN_SPEED_GIT_UPDATE:-1}" == "0" ]]; then
      echo "[qwen-speed] $name present (.git) — skip (QWEN_SPEED_GIT_UPDATE=0)"
      return 0
    fi
    echo "[qwen-speed] $name present — git pull --ff-only"
    if git -C "$dest" pull --ff-only 2>/dev/null; then
      echo "[qwen-speed] $name ff-only ok"
    else
      echo "[qwen-speed] WARN: $name ff-only failed or diverged — keeping local tree (no reset)" >&2
    fi
    return 0
  fi

  # folder exists but not our clone — do not clobber
  if [[ -d "$dest" ]]; then
    echo "[qwen-speed] $dest exists (no .git) — leave alone"
    return 0
  fi

  echo "[qwen-speed] clone $url → $dest"
  git clone --depth=1 "$url" "$dest"
}

# created: 2026-12-10T21:12:00-08:00
install_sageattention() {
  local py="$1"
  if "$py" -c "import sageattention" >/dev/null 2>&1; then
    echo "[qwen-speed] sageattention already importable ($py)"
    return 0
  fi
  echo "[qwen-speed] installing sageattention into $($py -V 2>&1)"
  if [[ -n "${SAGE_ATTN_WHEEL:-}" ]]; then
    "$py" -m pip install --break-system-packages -U "$SAGE_ATTN_WHEEL" \
      && return 0
  fi
  # Prefer prebuilt; build-from-source often dies on pod images
  if "$py" -m pip install --break-system-packages -U sageattention; then
    "$py" -c "import sageattention" && return 0
  fi
  echo "[qwen-speed] WARN: pip sageattention failed. Set SAGE_ATTN_WHEEL to a CUDA-matched wheel URL." >&2
  echo "[qwen-speed] WARN: KJ Sage node will error until sageattention imports." >&2
  return 0
}

# created: 2026-12-10T21:12:00-08:00
main() {
  local root py nodes stamp
  root="$(resolve_comfy_root)" || {
    echo "[qwen-speed] ERROR: ComfyUI main.py not found under /workspace/ComfyUI or /ComfyUI" >&2
    echo "[qwen-speed] Wait until Comfy tree exists, then re-run this script." >&2
    exit 1
  }
  py="$(resolve_comfy_python "$root")"
  nodes="$root/custom_nodes"
  stamp="$nodes/.qwen_speed_nodes.stamp"
  mkdir -p "$nodes"

  echo "[qwen-speed] COMFY_ROOT=$root"
  echo "[qwen-speed] PYTHON=$py"
  echo "[qwen-speed] custom_nodes=$nodes"

  clone_node "https://github.com/kijai/ComfyUI-KJNodes.git" "$nodes/ComfyUI-KJNodes"
  # KJNodes sometimes needs its requirements
  if [[ -f "$nodes/ComfyUI-KJNodes/requirements.txt" ]]; then
    "$py" -m pip install --break-system-packages -q -r "$nodes/ComfyUI-KJNodes/requirements.txt" \
      || echo "[qwen-speed] WARN: KJNodes requirements pip had errors" >&2
  fi

  clone_node \
    "https://github.com/T8mars/Comfyui-Qwen-Image-2.1-BlockCache-T8.git" \
    "$nodes/Comfyui-Qwen-Image-2.1-BlockCache-T8"

  install_sageattention "$py"

  date -Iseconds >"$stamp" 2>/dev/null || date >"$stamp"
  {
    echo "root=$root"
    echo "python=$py"
    echo "kj=$nodes/ComfyUI-KJNodes"
    echo "t8=$nodes/Comfyui-Qwen-Image-2.1-BlockCache-T8"
    "$py" -c "import sageattention; print('sageattention=ok')" 2>/dev/null \
      || echo "sageattention=MISSING"
  } >>"$stamp"

  echo "[qwen-speed] done — stamp $stamp"
  echo "[qwen-speed] Restart ComfyUI (or reload custom nodes) so PathchSageAttentionKJ + QwenImage21BlockCacheT8 appear."
}

main "$@"
