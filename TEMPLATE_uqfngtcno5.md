# Template `uqfngtcno5` — rundrop WAN2.2 SVI + Qwen 2.1 (no Flux / no Krea)
<!-- updated: 2026-12-10T16:45:00-08:00 — disk 150 GB -->
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-10T14:35:00-08:00 — Qwen first; Flux disabled -->
<!-- updated: 2026-12-10T22:18:00-08:00 — no Krea / no Flux VAEs (ae.safetensors); disk 250 -->

Plain wrapper on third-party image. **No volume disk / no mounts.** Creds → `exec /start.sh` only.

| | |
|---|---|
| Id | `uqfngtcno5` |
| Name | `rundrop WAN2.2 SVI + Qwen 2.1 (no Flux)` |
| Image | `ls250824/run-comfyui-wan2:19092026` |
| Container disk | **250 GB** — Qwen + Wan stack; do not pull Flux/Krea <!-- 2026-12-10T22:18:00-08:00 --> |
| Mounts | **none** — do not attach global at `/workspace` |
| Replaces | `50qjva6kfr` (deleted 2026-12-06T10:56) |

## Boot
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-06T11:25:00-08:00 -->

1. Seed ComfyUI-Login **only** at `/ComfyUI/login/PASSWORD` (image path).
2. `curl` + `bash` `pod/boot_pre.sh` — Jupyter `:8888` then Comfy upgrade path.
3. `exec /start.sh` — image moves `/ComfyUI` → `/workspace/ComfyUI`.

**Hard rule:** never `mkdir /workspace/ComfyUI` before `/start.sh`.  
**Hard rule:** after any MCP `update-template` (**args or env**), re-check Edit Template → Storage path is **`/mnt`** — console flips to `/workspace`. Prefer not PATCHing unless needed; when env PATCHing, **resend the full env map**. <!-- 2026-12-10T14:35:00-08:00 -->

## Download order (Qwen first · Flux/Krea off)
<!-- created: 2026-12-10T14:35:00-08:00 -->
<!-- updated: 2026-12-10T22:18:00-08:00 — ban Krea + Flux VAEs (ae.safetensors) -->

Hearmeman pulls `HF_MODEL_*N` ascending. Current map:

| Order | Slot | What |
|---|---|---|
| 1 | DiT/TE/VAE **1** | **Qwen-Image 2.1** DiT + **Heretic** TE + 2.1 VAE |
| 2 | TE **2** · DiT/TE/VAE **2** | Stock Qwen TE · **Edit-2511** DiT + Edit TE + classic VAE |
| 3 | DiT **3–4** · TE **4** · VAE **3** | Wan 2.2 high/low + UMT5 + Wan VAE |
| — | — | **Flux / Kontext / Krea / `ae.safetensors` / Flux LoRAs / Flux Civitai — removed** |

**VAEs kept:** `qwen_image_2.1_vae_bf16`, `qwen_image_vae` (Edit), `Wan2_1_VAE_fp32` only.  
**VAEs banned:** `ae.safetensors`, any Flux AE, any Krea VAE/DiT.

| Env (keep) | Value |
|---|---|
| `HF_MODEL_DIFFUSION_MODELS1` | `Comfy-Org/Qwen-Image-2.1` / `diffusion_models/qwen_image_2.1_int8_convrot.safetensors` |
| `HF_MODEL_TEXT_ENCODERS1` | Heretic W4A8 / `qwen3vl_8b_w4a8_heretic.safetensors` |
| `HF_MODEL_TEXT_ENCODERS2` | stock `qwen3vl_8b_int8_convrot` |
| `HF_MODEL_VAE1` | `qwen_image_2.1_vae_bf16` |
| `HF_MODEL_VAE2` | classic `qwen_image_vae` (Edit) |
| `HF_MODEL_VAE3` | `Wan2_1_VAE_fp32` |
| `HF_MODEL_DIFFUSION_MODELS2` | Edit-2511 int8_convrot |
| `HF_MODEL_DIFFUSION_MODELS3/4` | Wan 2.2 high/low lightx |
| `HF_MODEL_LORA1–9` | Wan/SVI/LightX/DR34 only (**no** Flux LORA10) |
| `CIVITAI_MODEL_LORA_URL1/2` | Wan Ultimate high/low only (**no** Flux NSFW URLs) |
| `download_krea2` | **`false`** — never enable on this template <!-- 2026-12-10T22:18:00-08:00 --> |
| `download_flux` / `DOWNLOAD_FLUX` | **unset / false** — never enable <!-- 2026-12-10T22:18:00-08:00 --> |
| `HF_TOKEN` | `{{ RUNPOD_SECRET_HF_TOKEN }}` |
| `CIVITAI_TOKEN` | `{{ RUNPOD_SECRET_CIVITAI_TOKEN }}` |

**Do not** add `HF_MODEL_VAE4+` for Flux `ae.safetensors` or Krea.  
`boot_pre.sh` promotes Qwen 2.1 + Edit/Heretic, upgrades Comfy ≥ **0.48** for 2.1 VAE detect, and **deletes** leftover Flux/Krea/`ae.safetensors` artifacts. `sidecar.py` health fails if those files reappear.

## Workflows
<!-- created: 2026-12-06T10:56:00-08:00 -->
<!-- updated: 2026-12-10T14:35:00-08:00 — WORKFLOW1 = heretic T2I; dropped flux-simple -->

| Env | File |
|---|---|
| `WORKFLOW1` | `workflows/qwen/heretic/qwen21_heretic_t2i_ui.json` |
| `WORKFLOW2` | `WAN22-i2v-SVI-20-pro_5s_lightx2v_motion_fix.json` |

## Connect
<!-- created: 2026-12-06T10:56:00-08:00 -->

| Port | Service | Creds |
|---|---|---|
| 8188 | ComfyUI | admin / wamu |
| 8888 | JupyterLab | token wamu |
| 9000 | Code-Server | wamu |

## Community vs Secure storage
<!-- created: 2026-12-10T11:30:00-08:00 -->

| Cloud | Global `/mnt` | Prefer LoRAs |
|---|---|---|
| **Community** | **Cannot mount** | Push [`loras/prod/`](../loras/prod/) → `/workspace/ComfyUI/models/loras/` |
| **Secure** | Optional global at **`/mnt` only** | Same push path |

## Deploy
<!-- created: 2026-12-10T14:35:00-08:00 -->

1. My Templates → **`uqfngtcno5`**
2. After any template PATCH: confirm Storage path **`/mnt`** (even if unused)
3. GPU: Community A6000 ~$0.33/hr or L40S/6000 Ada ≤ $2.50/hr
4. Wait for provisioning; Qwen should appear **before** Wan finishes
5. Push prod LoRA: `loras/prod/push_to_pod.ps1`
