#!/usr/bin/env bash
# created: 2026-12-06T09:45:00-08:00
# updated: 2026-12-10T00:10:00-08:00 — ensure ComfyUI has Qwen Image 2.1 VAE detect (≥0.48)
# updated: 2026-12-10T09:13:00-08:00 — Edit-2511 + Heretic TE promote/flatten
# updated: 2026-12-10T11:30:00-08:00 — HF cache falls back to /workspace when /mnt not mounted
# updated: 2026-12-10T21:12:00-08:00 — INSTALL_QWEN_SPEED → KJNodes + sage + T8 BlockCache
# updated: 2026-12-10T22:14:00-08:00 — never mkdir /workspace/ComfyUI before image move (main.py wipe)
# updated: 2026-12-10T22:18:00-08:00 — drop Flux/Krea/ae.safetensors paths; Qwen+Wan only
# updated: 2026-12-11T14:26:00-08:00 — Flux/Kontext/ae restored on template uqfngtcno5
# updated: 2026-12-13T06:45:00-08:00 — weight place: hardlink→symlink→cp (kill multi-GB boot cp)
# updated: 2026-12-13T07:33:00-08:00 — no symlink to /mnt (FUSE mmap slow); hardlink or local cp only
# updated: 2026-12-13T18:49:00-08:00 — parallel /mnt→disk cp; skip Edit-2511 promote (HOLD); drop cp -n warn
# Pre-start for template uqfngtcno5: Jupyter (wamuStudio seq) → HF/main checks → pack :8675
set -euo pipefail

POD_ID="${RUNPOD_POD_ID:-<podId>}"
COMFY_USER="${COMFYUI_USERNAME:-admin}"
COMFY_PASS="${COMFYUI_PASSWORD:-wamu}"
JUPYTER="${JUPYTER_PASSWORD:-wamu}"
CODE_PW="${PASSWORD:-wamu}"
RAW_BASE="${PACK_RAW_BASE:-https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main}"

port_up() {
  # updated: 2026-12-06T09:56:00-08:00
  local p="$1"
  if command -v ss >/dev/null 2>&1; then
    ss -ltn 2>/dev/null | grep -q ":${p} "
  elif command -v curl >/dev/null 2>&1; then
    curl -sf -o /dev/null --max-time 1 "http://127.0.0.1:${p}/"
  else
    return 1
  fi
}

start_jupyter() {
  # updated: 2026-12-06T11:45:00-08:00
  # Connect :8888 stays "Initializing" until something listens — do this FIRST.
  # Image ls250824 has NO jupyterlab; Runpod helper `jupyter-lab lab` dies on /lab.
  # Match wamuStudio boot.sh: pip if needed, jupyter-lab with NO trailing "lab".
  export PATH="/usr/local/bin:/usr/bin:${PATH:-}"
  if port_up 8888; then
    echo "[boot] Jupyter already listening :8888"
    return 0
  fi
  pkill -f 'jupyter-lab lab' 2>/dev/null || true
  sleep 1

  if ! command -v jupyter-lab >/dev/null 2>&1 && ! command -v jupyter >/dev/null 2>&1; then
    echo "[boot] jupyterlab missing — pip install --break-system-packages (Connect stays Initializing until done)"
    pip3 install --break-system-packages -q jupyterlab || {
      echo "[boot] WARN: jupyterlab install failed — :8888 stays Initializing" >&2
      return 1
    }
  fi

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
    echo "[boot] WARN: jupyter still missing — :8888 will stay Initializing" >&2
    return 1
  fi
}

echo "[connect] === cheat-sheet (pod id private to spinner) ==="
echo "[connect] 8188 ComfyUI     https://${POD_ID}-8188.proxy.runpod.net/login  user=${COMFY_USER} pass=${COMFY_PASS}"
echo "[connect] 8888 JupyterLab  https://${POD_ID}-8888.proxy.runpod.net/?token=${JUPYTER}"
echo "[connect] 9000 Code-Server https://${POD_ID}-9000.proxy.runpod.net  password=${CODE_PW}"
echo "[connect] 8675 Pack panel  https://${POD_ID}-8675.proxy.runpod.net/  healthz=/healthz"
echo "[connect] ==="

# HF cache: prefer durable /mnt when a real volume is mounted; else container disk.
# created: 2026-12-06T11:47:00-08:00
# updated: 2026-12-10T11:30:00-08:00 — Community has no global vol; /mnt is not durable
HF_CACHE_DEFAULT="/mnt/hf-cache"
if mountpoint -q /mnt 2>/dev/null || findmnt -n /mnt >/dev/null 2>&1; then
  echo "[boot] /mnt is a mount — using volume HF cache"
else
  HF_CACHE_DEFAULT="/workspace/hf-cache"
  echo "[boot] /mnt is NOT a mount (Community or no volume) — HF cache → /workspace/hf-cache"
fi
# If env still points at /mnt/hf-cache but /mnt is not a mount, override
case "${HF_HOME:-}" in
  /mnt/*)
    if ! mountpoint -q /mnt 2>/dev/null && ! findmnt -n /mnt >/dev/null 2>&1; then
      export HF_HOME="$HF_CACHE_DEFAULT"
      export HF_HUB_CACHE="$HF_CACHE_DEFAULT"
    fi
    ;;
esac
mkdir -p "${HF_HOME:-$HF_CACHE_DEFAULT}"
export HF_HOME="${HF_HOME:-$HF_CACHE_DEFAULT}"
export HF_HUB_CACHE="${HF_HUB_CACHE:-$HF_HOME}"
# Stale locks after stall-watchdog kills look like "stuck" forever
find /workspace/ComfyUI/models "$HF_HOME" -name '*.lock' -type f -delete 2>/dev/null || true
echo "[boot] HF_HOME=$HF_HOME (stall timeout from env HF_DOWNLOAD_STALL_TIMEOUT)"

# created: 2026-12-10T22:14:00-08:00
# comfyui-on-workspace.sh: if /workspace/ComfyUI exists it skips the move and rm -rf /ComfyUI.
# Any pre-start mkdir under /workspace/ComfyUI poisons a fresh pod and deletes the image tree.
if [[ -d /workspace/ComfyUI && ! -f /workspace/ComfyUI/main.py ]]; then
  if [[ -f /ComfyUI/main.py && ! -L /ComfyUI ]]; then
    echo "[boot] poison /workspace/ComfyUI (no main.py) — removing so image move can run"
    rm -rf /workspace/ComfyUI
  else
    echo "[boot] WARN: /workspace/ComfyUI incomplete and image /ComfyUI unavailable — Comfy will not start until restored" >&2
  fi
fi

# created: 2026-12-10T22:14:00-08:00 — only touch models under a tree that already has main.py
resolve_models_root() {
  if [[ -f /workspace/ComfyUI/main.py ]]; then
    echo /workspace/ComfyUI/models
    return 0
  fi
  if [[ -f /ComfyUI/main.py ]]; then
    echo /ComfyUI/models
    return 0
  fi
  return 1
}

# Place a weight at dest on local disk. Never symlink — /mnt is fuse.geesefs and
# Comfy mmap/load through a symlink to FUSE is painfully slow (known prior issue).
# Prefer hardlink (same FS only), else real cp onto container disk.
# created: 2026-12-13T06:45:00-08:00
# updated: 2026-12-13T07:28:00-08:00 — replace truncated dest (HF mid-download) when src is larger
# updated: 2026-12-13T07:33:00-08:00 — no symlink; replace existing symlinks with hardlink/cp
# updated: 2026-12-13T18:49:00-08:00 — plain cp (no -n warn); log GiB size
_link_or_cp() {
  local dest="$1" src="$2" tag="${3:-weight}"
  local dsz ssz gib
  # Resolve symlink src to real file (size/content) but never leave dest as a link.
  if [[ -L "$src" ]]; then
    src="$(readlink -f "$src" 2>/dev/null || realpath "$src" 2>/dev/null || echo "$src")"
  fi
  [[ -f "$src" ]] || return 1
  ssz="$(stat -c '%s' "$src" 2>/dev/null || stat -f '%z' "$src" 2>/dev/null || echo 0)"
  if [[ -L "$dest" ]]; then
    echo "[boot] ${tag} replace symlink $(basename "$dest") (no FUSE mmap)"
    rm -f "$dest"
  elif [[ -e "$dest" ]]; then
    dsz="$(stat -c '%s' "$dest" 2>/dev/null || stat -f '%z' "$dest" 2>/dev/null || echo 0)"
    # Same size → already a real local file. Smaller = truncated HF drop — replace.
    if [[ "$dsz" -ge "$ssz" && "$ssz" -gt 0 ]]; then
      return 0
    fi
    echo "[boot] ${tag} replace truncated $(basename "$dest") (${dsz} < ${ssz})"
    rm -f "$dest"
  fi
  mkdir -p "$(dirname "$dest")"
  if ln "$src" "$dest" 2>/dev/null; then
    echo "[boot] ${tag} hardlink $(basename "$dest")"
    return 0
  fi
  # Cross-FS (/mnt fuse → overlay): real copy onto container disk.
  # Dest already absent after checks above — plain cp (avoid GNU cp -n portability warn).
  gib="$(awk -v s="$ssz" 'BEGIN{printf "%.1f", s/1024/1024/1024}')"
  echo "[boot] ${tag} cp $(basename "$dest") (${gib}G from /mnt→disk)…"
  cp "$src" "$dest" && echo "[boot] ${tag} cp done $(basename "$dest")"
}

# Background job list for parallel /mnt→disk places (cold boot wall-clock ≈ largest file).
# created: 2026-12-13T18:49:00-08:00
_PROMOTE_PIDS=()
_wait_promotes() {
  local p rc=0
  for p in "${_PROMOTE_PIDS[@]:-}"; do
    wait "$p" || rc=1
  done
  _PROMOTE_PIDS=()
  return "$rc"
}

# Flat loras only: promote nested HF drops (Kijai LoRAs/...) to models/loras/<basename>
# updated: 2026-12-06T11:59:00-08:00
# updated: 2026-12-10T22:14:00-08:00 — resolve via main.py; never mkdir workspace ComfyUI
flatten_loras() {
  local models root
  models="$(resolve_models_root)" || return 0
  root="$models/loras"
  [[ -d "$root" ]] || return 0
  find "$root" -mindepth 2 -type f -name '*.safetensors' -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        local b; b="$(basename "$f")"
        if [[ ! -e "$root/$b" ]]; then
          mv "$f" "$root/$b" && echo "[boot] flattened lora $b"
        fi
      done
  rm -rf "$root/LoRAs" 2>/dev/null || true
}
flatten_loras
# Flatten Kontext (and any nested diffusion) into models/diffusion_models/<basename>
# updated: 2026-12-07T12:56:00-08:00
# updated: 2026-12-09T23:50:00-08:00 — never flatten Qwen-Image 2.1 (workflows need split_files/)
# updated: 2026-12-10T22:14:00-08:00 — resolve via main.py; never mkdir workspace ComfyUI
flatten_diffusion() {
  local models root
  models="$(resolve_models_root)" || return 0
  root="$models/diffusion_models"
  [[ -d "$root" ]] || return 0
  find "$root" -mindepth 2 -type f -name '*.safetensors' -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        local b; b="$(basename "$f")"
        # keep Qwen 2.1 under split_files/ for UI widget paths
        case "$b" in
          qwen_image_2.1*) continue ;;
        esac
        if [[ ! -e "$root/$b" ]]; then
          mv "$f" "$root/$b" && echo "[boot] flattened diffusion $b"
        fi
      done
  # updated: 2026-12-11T14:26:00-08:00 — Flux/Kontext flatten OK again (exclude Qwen 2.1 only)
}
flatten_diffusion

# created: 2026-12-10T22:18:00-08:00
# updated: 2026-12-11T14:26:00-08:00 — Flux restored; only strip Krea leftovers (not Flux Dev/ae)
skip_krea_artifacts() {
  local models
  models="$(resolve_models_root)" || return 0
  local f
  for f in \
    "$models/diffusion_models/flux1-krea-dev.safetensors" \
    "$models/diffusion_models/flux1-krea-dev_fp8_scaled.safetensors"
  do
    if [[ -e "$f" ]]; then
      rm -f "$f" && echo "[boot] removed Krea artifact $(basename "$f")"
    fi
  done
  find "$models" -type f \( -iname '*krea*.safetensors' \) ! -path '*/loras/*' -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        rm -f "$f" && echo "[boot] removed Krea leftover $(basename "$f")"
      done
}
skip_krea_artifacts

# Qwen-Image 2.1 → Comfy split_files/ paths (HF repo has no split_files/ prefix)
# created: 2026-12-09T23:50:00-08:00
# updated: 2026-12-10T22:14:00-08:00 — never mkdir /workspace/ComfyUI before image move
# updated: 2026-12-13T06:45:00-08:00 — /mnt first + _link_or_cp (no multi-GB boot cp)
# updated: 2026-12-13T18:49:00-08:00 — DiT/TE/VAE (+ heretic) place in parallel
ensure_qwen21_split_files() {
  local models dm te vae
  models="$(resolve_models_root)" || {
    echo "[boot] skip qwen21 split_files — Comfy main.py not present yet"
    return 0
  }
  dm="$models/diffusion_models"
  te="$models/text_encoders"
  vae="$models/vae"
  mkdir -p "$dm/split_files/diffusion_models" "$te/split_files/text_encoders" "$vae/split_files/vae" \
    /mnt/models/qwen-image-2.1/diffusion_models /mnt/models/qwen-image-2.1/text_encoders /mnt/models/qwen-image-2.1/vae \
    /mnt/models/text_encoders
  _promote() {
    # created: 2026-12-13T06:45:00-08:00 — try sources in order; link not cp
    # updated: 2026-12-13T07:28:00-08:00 — no early exist-skip; _link_or_cp replaces truncates
    local dest="$1"; shift
    local src
    for src in "$@"; do
      if [[ -f "$src" || -L "$src" ]]; then
        _link_or_cp "$dest" "$src" "qwen21" && return 0
      fi
    done
    return 1
  }

  # Prefer /mnt as *source*; place hardlink/cp onto local disk in parallel (never symlink).
  # updated: 2026-12-13T07:33:00-08:00
  # updated: 2026-12-13T18:49:00-08:00 — parallel
  echo "[boot] qwen21 place DiT/TE/VAE/heretic in parallel from /mnt…"
  _PROMOTE_PIDS=()
  ( _promote "$dm/split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors" \
      "/mnt/models/qwen-image-2.1/diffusion_models/qwen_image_2.1_int8_convrot.safetensors" \
      "$dm/qwen_image_2.1_int8_convrot.safetensors" \
      "$dm/diffusion_models/qwen_image_2.1_int8_convrot.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  ( _promote "$te/split_files/text_encoders/qwen3vl_8b_int8_convrot.safetensors" \
      "/mnt/models/qwen-image-2.1/text_encoders/qwen3vl_8b_int8_convrot.safetensors" \
      "$te/qwen3vl_8b_int8_convrot.safetensors" \
      "$te/text_encoders/qwen3vl_8b_int8_convrot.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  ( _promote "$vae/split_files/vae/qwen_image_2.1_vae_bf16.safetensors" \
      "/mnt/models/qwen-image-2.1/vae/qwen_image_2.1_vae_bf16.safetensors" \
      "$vae/qwen_image_2.1_vae_bf16.safetensors" \
      "$vae/vae/qwen_image_2.1_vae_bf16.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  # Heretic TE needed for T2I; place with the trio (was sequential after Edit promote).
  ( _link_or_cp "$te/qwen3vl_8b_w4a8_heretic.safetensors" \
      "/mnt/models/text_encoders/qwen3vl_8b_w4a8_heretic.safetensors" "qwen21/heretic" \
    || _link_or_cp "$te/qwen3vl_8b_w4a8_heretic.safetensors" \
      "$te/text_encoders/qwen3vl_8b_w4a8_heretic.safetensors" "qwen21/heretic" \
    || true ) &
  _PROMOTE_PIDS+=($!)
  _wait_promotes || true
  echo "[boot] qwen21 place parallel done"

  # durable onto /mnt when Comfy already has them and /mnt missing (rare; skip if present)
  for pair in \
    "$dm/split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors:/mnt/models/qwen-image-2.1/diffusion_models/qwen_image_2.1_int8_convrot.safetensors" \
    "$te/split_files/text_encoders/qwen3vl_8b_int8_convrot.safetensors:/mnt/models/qwen-image-2.1/text_encoders/qwen3vl_8b_int8_convrot.safetensors" \
    "$vae/split_files/vae/qwen_image_2.1_vae_bf16.safetensors:/mnt/models/qwen-image-2.1/vae/qwen_image_2.1_vae_bf16.safetensors" \
    "$te/qwen3vl_8b_w4a8_heretic.safetensors:/mnt/models/text_encoders/qwen3vl_8b_w4a8_heretic.safetensors"; do
    local s="${pair%%:*}" d="${pair##*:}"
    if [[ -e "$s" && ! -e "$d" ]]; then
      _link_or_cp "$d" "$s" "qwen21→mnt" || true
    fi
  done
}
ensure_qwen21_split_files

# Flat promote nested TE/VAE drops (Edit 2.5-VL TE, Heretic, classic qwen_image_vae)
# created: 2026-12-10T09:13:00-08:00
# updated: 2026-12-10T22:14:00-08:00 — resolve via main.py; never mkdir workspace ComfyUI
flatten_text_encoders() {
  local models root
  models="$(resolve_models_root)" || return 0
  root="$models/text_encoders"
  [[ -d "$root" ]] || return 0
  find "$root" -mindepth 2 -type f \( -name '*.safetensors' -o -name '*.gguf' \) -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        local b; b="$(basename "$f")"
        # keep stock Qwen 2.1 INT8 under split_files/ for UI widget paths
        case "$b" in
          qwen3vl_8b_int8_convrot.safetensors) continue ;;
        esac
        if [[ ! -e "$root/$b" ]]; then
          mv "$f" "$root/$b" && echo "[boot] flattened text_encoder $b"
        fi
      done
}
flatten_text_encoders

# updated: 2026-12-10T22:14:00-08:00 — resolve via main.py; never mkdir workspace ComfyUI
flatten_vae() {
  local models root
  models="$(resolve_models_root)" || return 0
  root="$models/vae"
  [[ -d "$root" ]] || return 0
  find "$root" -mindepth 2 -type f -name '*.safetensors' -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        local b; b="$(basename "$f")"
        case "$b" in
          qwen_image_2.1_vae_bf16.safetensors) continue ;;
        esac
        if [[ ! -e "$root/$b" ]]; then
          mv "$f" "$root/$b" && echo "[boot] flattened vae $b"
        fi
      done
}
flatten_vae

# Qwen-Image-Edit 2511 DiT + 2.5-VL TE + classic VAE (HOLD Edit — off by default)
# Heretic TE is placed in ensure_qwen21_split_files (parallel with 2.1 stack).
# created: 2026-12-10T09:13:00-08:00
# updated: 2026-12-10T22:14:00-08:00 — never mkdir /workspace/ComfyUI before image move
# updated: 2026-12-13T06:45:00-08:00 — /mnt first + _link_or_cp
# updated: 2026-12-13T18:49:00-08:00 — skip Edit-2511 unless PROMOTE_EDIT_2511=1 (saves ~30G cold boot)
ensure_qwen_edit_heretic() {
  local models dm te vae
  models="$(resolve_models_root)" || {
    echo "[boot] skip edit/heretic promote — Comfy main.py not present yet"
    return 0
  }
  # Heretic already handled in ensure_qwen21_split_files.
  if [[ "${PROMOTE_EDIT_2511:-0}" != "1" ]]; then
    echo "[boot] skip Edit-2511 promote (HOLD; set PROMOTE_EDIT_2511=1 to copy ~30G)"
    return 0
  fi
  dm="$models/diffusion_models"
  te="$models/text_encoders"
  vae="$models/vae"
  mkdir -p "$dm" "$te" "$vae" \
    /mnt/models/qwen-image-edit-2511/diffusion_models \
    /mnt/models/qwen-image-edit-2511/text_encoders \
    /mnt/models/qwen-image-edit-2511/vae
  _promote() {
    # created: 2026-12-13T06:45:00-08:00
    # updated: 2026-12-13T07:28:00-08:00 — no early exist-skip; _link_or_cp replaces truncates
    local dest="$1"; shift
    local src
    for src in "$@"; do
      if [[ -f "$src" || -L "$src" ]]; then
        _link_or_cp "$dest" "$src" "edit2511" && return 0
      fi
    done
    return 1
  }

  echo "[boot] Edit-2511 place DiT/TE/VAE in parallel from /mnt…"
  _PROMOTE_PIDS=()
  ( _promote "$dm/qwen_image_edit_2511_int8_convrot.safetensors" \
      "/mnt/models/qwen-image-edit-2511/diffusion_models/qwen_image_edit_2511_int8_convrot.safetensors" \
      "$dm/split_files/diffusion_models/qwen_image_edit_2511_int8_convrot.safetensors" \
      "$dm/diffusion_models/qwen_image_edit_2511_int8_convrot.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  ( _promote "$te/qwen_2.5_vl_7b_fp8_scaled.safetensors" \
      "/mnt/models/qwen-image-edit-2511/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors" \
      "$te/split_files/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors" \
      "$te/text_encoders/qwen_2.5_vl_7b_fp8_scaled.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  ( _promote "$vae/qwen_image_vae.safetensors" \
      "/mnt/models/qwen-image-edit-2511/vae/qwen_image_vae.safetensors" \
      "$vae/split_files/vae/qwen_image_vae.safetensors" \
      "$vae/vae/qwen_image_vae.safetensors" || true ) &
  _PROMOTE_PIDS+=($!)
  _wait_promotes || true
  echo "[boot] Edit-2511 place parallel done"
}
ensure_qwen_edit_heretic

# Image ships ComfyUI 0.36.0 which misloads qwen_image_2.1_vae as Wan 2.2 (shape mismatch).
# PR #16400 (Qwen Image 2.1) needs Comfy ≥ ~0.48 — pull origin/master when detector missing.
# created: 2026-12-10T00:10:00-08:00
ensure_comfy_qwen21_vae() {
  local root=""
  if [[ -f /workspace/ComfyUI/comfy/sd.py ]]; then
    root=/workspace/ComfyUI
  elif [[ -f /ComfyUI/comfy/sd.py ]]; then
    root=/ComfyUI
  else
    echo "[boot] WARN: ComfyUI sd.py not found — skip Qwen 2.1 VAE version check"
    return 0
  fi
  if grep -q 'Qwen Image 2.1 VAE' "$root/comfy/sd.py" 2>/dev/null; then
    echo "[boot] ComfyUI already has Qwen Image 2.1 VAE detect ($root)"
    return 0
  fi
  if [[ ! -d "$root/.git" ]]; then
    echo "[boot] WARN: $root is not a git checkout — cannot auto-upgrade for Qwen 2.1 VAE" >&2
    return 0
  fi
  # updated: 2026-12-10T12:20:00-08:00 — Hearmeman image is detached/shallow; use FETCH_HEAD + pip reqs
  echo "[boot] ComfyUI missing Qwen Image 2.1 VAE detect — upgrading $root → FETCH_HEAD (master)"
  (
    cd "$root"
    git fetch origin master --depth=1 2>/dev/null \
      || git fetch origin master 2>/dev/null \
      || git fetch origin master:refs/remotes/origin/master --force
    git stash push -u -m "boot_pre-pre-qwen21-vae" 2>/dev/null || true
    git reset --hard FETCH_HEAD 2>/dev/null \
      || git reset --hard origin/master 2>/dev/null \
      || git checkout -B master origin/master
    # master needs matching wheels (comfy-aimdo.storage etc.)
    if [[ -f requirements.txt ]]; then
      pip install -r requirements.txt --break-system-packages -q \
        || pip install -U comfy-aimdo comfy-kitchen --break-system-packages -q \
        || true
    fi
  ) && echo "[boot] ComfyUI upgraded for Qwen 2.1 VAE" \
    || echo "[boot] WARN: ComfyUI upgrade failed — qwen_image_2.1_vae may WanVAE-mismatch" >&2
}
ensure_comfy_qwen21_vae

# Qwen T2I speed stack: latch KJNodes + sageattention + T8 onto live Comfy root/python
# created: 2026-12-10T21:12:00-08:00
# Env: INSTALL_QWEN_SPEED=0 to skip · SAGE_ATTN_WHEEL=https://…whl if pip fails
ensure_qwen_speed_nodes() {
  local script="/tmp/install_qwen_speed_nodes.sh"
  if [[ "${INSTALL_QWEN_SPEED:-1}" == "0" ]]; then
    echo "[boot] INSTALL_QWEN_SPEED=0 — skip speed nodes"
    return 0
  fi
  if ! curl -fsSL "${RAW_BASE}/pod/install_qwen_speed_nodes.sh" -o "$script"; then
    echo "[boot] WARN: could not fetch install_qwen_speed_nodes.sh from pack" >&2
    return 0
  fi
  chmod +x "$script"
  bash "$script" || echo "[boot] WARN: install_qwen_speed_nodes failed (see log)" >&2
}
ensure_qwen_speed_nodes

# Image downloads often finish after this script; re-run once Comfy is up (best-effort)
# updated: 2026-12-10T09:13:00-08:00 — also flatten TE/VAE + Edit/Heretic promote
# updated: 2026-12-10T21:12:00-08:00 — retry speed-node install after Comfy tree settles
# updated: 2026-12-10T22:18:00-08:00 — also skip Flux/Krea artifacts after HF settles
# updated: 2026-12-11T14:26:00-08:00 — only Krea strip; keep Flux/ae
# updated: 2026-12-13T06:45:00-08:00 — call skip_krea_artifacts (renamed)
( sleep 180; flatten_loras; flatten_diffusion; flatten_text_encoders; flatten_vae; ensure_qwen21_split_files; ensure_qwen_edit_heretic; ensure_qwen_speed_nodes; skip_krea_artifacts ) >/tmp/flatten_loras.log 2>&1 &

# FIRST: bring :8888 up so Connect leaves Initializing (before any exit 1 checks)
# updated: 2026-12-06T11:45:00-08:00
start_jupyter || true

# HF token for gated Qwen/Wan/Flux AE pulls (Krea still off)
# updated: 2026-12-06T09:45:00-08:00
# updated: 2026-12-10T22:18:00-08:00 — reword; Flux.1 Dev no longer on template
if [[ -z "${HF_TOKEN:-}" ]]; then
  echo "[boot] ERROR: HF_TOKEN is empty. Gated HF pulls (Qwen/Wan packs) need a Hugging Face token." >&2
  echo "[boot] Fix: set Runpod secret HF_TOKEN on the template/pod, then restart." >&2
  exit 1
fi
echo "[boot] HF_TOKEN present (value not printed)"
echo "[boot] Flux Dev + ae.safetensors enabled (no Kontext required); Krea stays off"

# Hard fail if ComfyUI tree is gone (volume at /workspace OR pre-start mkdir /workspace/ComfyUI)
# updated: 2026-12-06T11:25:00-08:00
if [[ ! -f /ComfyUI/main.py ]] && [[ ! -f /workspace/ComfyUI/main.py ]]; then
  echo "[boot] ERROR: ComfyUI main.py missing." >&2
  echo "[boot] ERROR: Causes: (1) global vol at /workspace — remount /mnt; (2) wrapper mkdir /workspace/ComfyUI before /start.sh." >&2
  exit 1
fi

mkdir -p /tmp/svi-qwen-wan-pack
if ! curl -fsSL "${RAW_BASE}/pod/sidecar.py" -o /tmp/svi-qwen-wan-pack/sidecar.py; then
  echo "[boot] WARN: could not download pack sidecar — continuing without :8675"
  exit 0
fi

if port_up 8675; then
  echo "[boot] pack panel already on :8675"
else
  nohup python3 /tmp/svi-qwen-wan-pack/sidecar.py >/tmp/svi-qwen-wan-pack/sidecar.log 2>&1 &
  echo "[boot] pack panel :8675 pid=$! log=/tmp/svi-qwen-wan-pack/sidecar.log"
fi
