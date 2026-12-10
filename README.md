# rundrop-comfy-workflows
<!-- created: 2026-12-06T00:42:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 — pack docs + :8675 panel -->
<!-- updated: 2026-12-06T11:30:00-08:00 — template id uqfngtcno5 + MCP mount footgun -->
<!-- updated: 2026-12-10T00:10:00-08:00 — Qwen 2.1 VAE Comfy upgrade + workflows/qwen -->
<!-- updated: 2026-12-10T12:28:00-08:00 — boot_pre FETCH_HEAD + pip for Hearmeman detached Comfy -->

Prompt-blank ComfyUI workflows + **operator pack** for Runpod template **`uqfngtcno5`** (Wan SVI + Flux + Qwen 2.1; was `50qjva6kfr`).

**Pod deploy:** https://console.runpod.io/deploy?template=uqfngtcno5  
**Hub:** `.runpod/` + `handler.py` — see [`HUB_PUBLISH.md`](HUB_PUBLISH.md).

**Agent rule:** never `update-template` `args` alone — it can flip Storage mount path `/mnt` → `/workspace`. See [`CONNECT.md`](CONNECT.md)#mcp--api-update-template-known-footgun.

## Operator docs
<!-- created: 2026-12-06T09:45:00-08:00 -->

| Doc | What |
|---|---|
| [`CONNECT.md`](CONNECT.md) | Ports + **admin/wamu** + mount / cred / MCP footguns |
| [`DURATION.md`](DURATION.md) | 5 / 10 / 15 / 20 (+ optional 30) via `chunk_size` |
| [`LORA_NOTES.md`](LORA_NOTES.md) | Stock LoRAs — when to use which (not ID LoRAs) |
| [`FLUX_TO_WAN.md`](FLUX_TO_WAN.md) | Flux still → Wan I2V handoff (dir convention) |
| [`THIRD_PARTY.md`](THIRD_PARTY.md) | Provenance / upstream credit |
| `pod/boot_pre.sh` + `pod/sidecar.py` | Boot cheat-sheet, HF_TOKEN fail, **:8675** `/healthz`, Qwen 2.1 split_files + Comfy ≥0.48 VAE fix (`FETCH_HEAD` + `pip -r requirements` — image ships 0.36 detached/shallow) <!-- 2026-12-10T12:28:00-08:00 --> |
| [`workflows/qwen/`](workflows/qwen/) | Qwen-Image **2.1** (+ `heretic/`) flat DiT/VAE paths — needs Comfy **≥0.48** for VAE <!-- 2026-12-10T12:28:00-08:00 --> |

Raw WF URLs: `https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main/<file>.json`

## Notes — passwords (intentional plaintext)
<!-- created: 2026-12-06T09:35:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

Connect URLs are `https://<podId>-PORT.proxy.runpod.net` — the **pod id is only known to whoever spun that pod**.

| Port | Service | Username | Password |
|---|---|---|---|
| **8188** | ComfyUI `/login` | `admin` | `wamu` |
| **8888** | JupyterLab | — | `wamu` |
| **9000** | Code-Server | — | `wamu` |
| **8675** | Pack panel | — | open |
