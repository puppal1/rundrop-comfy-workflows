# WAN22 SVI + Qwen on Runpod Hub
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-06T11:30:00-08:00 — template id uqfngtcno5 -->
<!-- updated: 2026-12-10T22:18:00-08:00 — no Flux/Krea/ae.safetensors -->

Prompt-blank **Wan 2.2 SVI** + **Qwen-Image 2.1** ComfyUI stack for template **`uqfngtcno5`** (no Flux / no Krea / no `ae.safetensors`).

| Mode | What you get |
|---|---|
| **Hub smoke (this Dockerfile)** | `handler.py` ping → 200 OK for Hub build/test |
| **Pod deploy (real gens)** | Template `uqfngtcno5` → Comfy `:8188` + Jupyter `:8888` + Code-Server `:9000` |

## Credentials (plaintext on purpose)
<!-- created: 2026-12-06T09:35:00-08:00 -->

Connect URLs include your **pod id** (only visible to who spun it):

| Port | Service | Username | Password |
|---|---|---|---|
| **8188** | ComfyUI `/login` | `admin` | `wamu` |
| **8888** | JupyterLab | — | `wamu` |
| **9000** | Code-Server | — | `wamu` |

## Next after Hub approve
<!-- created: 2026-12-06T09:35:00-08:00 -->

1. Deploy as **Pod** (200 GB disk; L40S / A6000 class fine for SVI).
2. Open `https://<podId>-8188.proxy.runpod.net/login` → **admin / wamu**
3. Load WORKFLOW1–6 (prompt-blank Wan SVI / Flux).

Pod template also: https://console.runpod.io/deploy?template=uqfngtcno5

**Mount:** global vol path **`/mnt` only** (never `/workspace`). After any MCP `update-template`, re-check Edit Template → Storage path is `/mnt` — args-only PATCH can flip it to `/workspace`.
