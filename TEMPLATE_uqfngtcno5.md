# Template `uqfngtcno5` — rundrop WAN2.2 SVI + Qwen 2.1 + Flux
<!-- updated: 2026-12-13T07:36:00-08:00 — hard rule: never symlink weights to /mnt (FUSE load slow) -->
<!-- updated: 2026-12-13T18:49:00-08:00 — parallel /mnt→disk place; skip Edit-2511 cold boot -->
<!-- updated: 2026-12-11T14:30:00-08:00 — Flux Dev+ae only; Kontext not required -->
<!-- updated: 2026-12-11T14:26:00-08:00 — Flux Dev/Kontext/ae restored -->
<!-- updated: 2026-12-10T16:45:00-08:00 — disk 150 GB -->
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-10T14:35:00-08:00 — Qwen first; Flux disabled -->
<!-- updated: 2026-12-10T22:18:00-08:00 — no Krea / no Flux VAEs (ae.safetensors); disk 250 -->

Plain wrapper on third-party image. **No volume disk / no mounts.** Creds → `exec /start.sh` only.

| | |
|---|---|
| Id | `uqfngtcno5` |
| Name | `rundrop WAN2.2 SVI Qwen 2.1 + Flux` |
| Image | `ls250824/run-comfyui-wan2:19092026` |
| Container disk | **250 GB** — Qwen + Wan + Flux Dev (+ ae) <!-- 2026-12-11T14:30:00-08:00 --> |
| Mounts | **none** — do not attach global at `/workspace` |
| Replaces | `50qjva6kfr` (deleted 2026-12-06T10:56) |

## Boot
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-06T11:25:00-08:00 -->
<!-- updated: 2026-12-13T07:36:00-08:00 — weight place: hardlink/cp only -->

1. Seed ComfyUI-Login **only** at `/ComfyUI/login/PASSWORD` (image path).
2. `curl` + `bash` `pod/boot_pre.sh` @ commit **`PLACEHOLDER`** (no-symlink place) — Jupyter `:8888` then Comfy upgrade path. <!-- 2026-12-13T07:36:00-08:00 -->
3. `exec /start.sh` — image moves `/ComfyUI` → `/workspace/ComfyUI`.

**Hard rule:** never `mkdir /workspace/ComfyUI` before `/start.sh`.  
**Hard rule:** after any MCP `update-template` (**args or env**), re-check Edit Template → Storage path is **`/mnt`** — console flips to `/workspace`. Prefer not PATCHing unless needed; when env PATCHing, **resend the full env map**. <!-- 2026-12-10T14:35:00-08:00 -->  
**Hard rule:** **never symlink** Comfy weights to `/mnt` (fuse.geesefs). Load/mmap through FUSE is painfully slow — known prior issue. `boot_pre.sh` uses **hardlink** (same FS) or **real `cp`** onto container disk; `/mnt` is source/cache only. <!-- 2026-12-13T07:36:00-08:00 -->

## Download order (Qwen first · Flux after Wan · Krea off)
<!-- created: 2026-12-10T14:35:00-08:00 -->
<!-- updated: 2026-12-11T14:30:00-08:00 — Kontext DiT dropped -->
<!-- updated: 2026-12-11T14:26:00-08:00 — restore Flux Dev + Kontext + ae -->

Hearmeman pulls `HF_MODEL_*N` ascending. Current map:

| Order | Slot | What |
|---|---|---|
| 1 | DiT/TE/VAE **1** | **Qwen-Image 2.1** DiT + **Heretic** TE + 2.1 VAE |
| 2 | TE **2** · DiT/TE/VAE **2** | Stock Qwen TE · **Edit-2511** DiT + Edit TE + classic VAE |
| 3 | DiT **3–4** · TE **4** · VAE **3** | Wan 2.2 high/low + UMT5 + Wan VAE |
| 4 | DiT **5** · TE **5–6** · VAE **4** | **Flux Dev fp8** + CLIP-L/T5 + **`ae.safetensors`** (no Kontext) |
| — | LORA **10** · Civitai **3–4** | aidma unlock + NSFW_master + detailed_pussy |

**VAEs:** Qwen 2.1 + Edit + Wan + **Flux `ae.safetensors`**.  
**Still banned:** Krea DiT/VAE (`download_krea2=false`).

| Env (keep) | Value |
|---|---|
| `HF_MODEL_DIFFUSION_MODELS1` | `Comfy-Org/Qwen-Image-2.1` / `diffusion_models/qwen_image_2.1_int8_convrot.safetensors` |
| `HF_MODEL_TEXT_ENCODERS1` | Heretic W4A8 / `qwen3vl_8b_w4a8_heretic.safetensors` |
| `HF_MODEL_VAE1` | `qwen_image_2.1_vae_bf16` |
| `HF_MODEL_DIFFUSION_MODELS3/4` | Wan 2.2 high/low lightx |
| `HF_MODEL_DIFFUSION_MODELS5` | `Comfy-Org/flux1-dev` / `flux1-dev-fp8.safetensors` |
| `HF_MODEL_TEXT_ENCODERS5/6` | `clip_l` + `t5xxl_fp8_e4m3fn` |
| `HF_MODEL_VAE4` | `black-forest-labs/FLUX.1-dev` / `ae.safetensors` |
| `download_krea2` | **`false`** |
| `HF_TOKEN` | `{{ RUNPOD_SECRET_HF_TOKEN }}` (needed for gated AE) |
| `CIVITAI_TOKEN` | `{{ RUNPOD_SECRET_CIVITAI_TOKEN }}` |

`boot_pre.sh` promotes Qwen paths (**hardlink/cp, never symlink to `/mnt`**), upgrades Comfy ≥ **0.48**, keeps Flux/ae, strips **Krea** only, replaces truncated HF drops. Push hub `pod/boot_pre.sh` + `sidecar.py` after changes. <!-- 2026-12-13T07:36:00-08:00 -->

## Workflows
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-11T14:26:00-08:00 — WORKFLOW3 = flux-simple -->

| Env | File |
|---|---|
| `WORKFLOW1` | `workflows/qwen/heretic/qwen21_heretic_t2i_ui.json` |
| `WORKFLOW2` | `WAN22-i2v-SVI-20-pro_5s_lightx2v_motion_fix.json` |
| `WORKFLOW3` | `flux-simple-dev11.json` |

## Connect
<!-- created: 2026-12-06T10:56:00-08:00 -->

| Port | Service | Creds |
|---|---|---|
| 8188 | ComfyUI | admin / wamu |
| 8888 | JupyterLab | token wamu |
| 9000 | Code-Server | wamu |

## Deploy
<!-- created: 2026-12-10T14:35:00-08:00 -->
<!-- updated: 2026-12-11T14:26:00-08:00 -->

1. My Templates → **`uqfngtcno5`**
2. After any template PATCH: confirm Storage path **`/mnt`** (even if unused)
3. GPU: Community A6000 ~$0.33/hr or L40S/6000 Ada ≤ $2.50/hr
4. Wait for provisioning; Qwen first, then Wan, then Flux (~17G DiT)
5. Push prod LoRA: `loras/prod/push_to_pod.ps1`
