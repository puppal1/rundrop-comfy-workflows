# rundrop-comfy-workflows
<!-- created: 2026-12-06T00:42:00-08:00 -->
<!-- updated: 2026-12-06T09:35:00-08:00 — Hub scaffold + creds notes -->

Prompt-blank ComfyUI workflows for Runpod template **`50qjva6kfr`** (Wan SVI + Flux).

Raw URLs: `https://raw.githubusercontent.com/puppal1/rundrop-comfy-workflows/main/<file>.json`

**Pod deploy:** https://console.runpod.io/deploy?template=50qjva6kfr  
**Hub:** scaffold in `.runpod/` — see [`HUB_PUBLISH.md`](HUB_PUBLISH.md).

## Notes — passwords (intentional plaintext)
<!-- created: 2026-12-06T09:35:00-08:00 -->

Connect URLs are `https://<podId>-PORT.proxy.runpod.net` — the **pod id is only known to whoever spun that pod**. Do not paste pod URLs into public chats.

| Port | Service | Username | Password |
|---|---|---|---|
| **8188** | ComfyUI `/login` | `admin` | `wamu` |
| **8888** | JupyterLab | — | `wamu` |
| **9000** | Code-Server | — | `wamu` |
