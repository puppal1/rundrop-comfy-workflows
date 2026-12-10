# Connect cheat-sheet — template `uqfngtcno5` (was `50qjva6kfr`)
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:56:00-08:00 — port labels + Jupyter /lab note -->
<!-- updated: 2026-12-06T11:25:00-08:00 — template id + cred-seed footgun -->

Pod id is only known to whoever spun the Pod. Do not paste proxy URLs in public chats.

Runpod Connect UI often shows unlabeled **HTTP Service** — map by port:

| Port | Console label (typical) | Real service | Creds |
|---|---|---|---|
| **8188** | HTTP Service | **ComfyUI** `/login` | user **`admin`** / password **`wamu`** |
| **8888** | Jupyter Lab | **JupyterLab** | token **`wamu`** |
| **9000** | HTTP Service | **Code-Server** | password **`wamu`** |
| **8675** | HTTP Service | **Pack panel** (health + this sheet) | open URL (no extra login) |

```text
https://<podId>-8188.proxy.runpod.net/login
https://<podId>-8888.proxy.runpod.net/?token=wamu
https://<podId>-9000.proxy.runpod.net
https://<podId>-8675.proxy.runpod.net/
https://<podId>-8675.proxy.runpod.net/healthz
```

Also printed once at Pod boot (`[connect]` lines).

**Comfy `:8188`:** Connect UI sometimes appends `?token=wamu` — **strip it**. Comfy auth is **`/login`** with user `admin` / password `wamu`, not a query token.  
<!-- updated: 2026-12-06T11:34:00-08:00 -->
Use: `https://<podId>-8188.proxy.runpod.net/login` (no `?token=`).

## Jupyter stuck Initializing
<!-- created: 2026-12-06T09:56:00-08:00 -->
<!-- updated: 2026-12-06T11:45:00-08:00 — Connect stays Initializing until :8888 listens -->

Connect shows **Initializing** until something answers on **`:8888`**. That is normal for the first ~30–90s while `pip install jupyterlab` runs.

Causes if it never leaves Initializing:
1. Image **`ls250824/run-comfyui-wan2` does not ship jupyterlab** (unlike wamuStudio).
2. Runpod helper may run `jupyter-lab lab` → dies on `/lab`.
3. Old boot ran Jupyter *after* hard-fail checks / only via GitHub curl — skipped on failure.

Fix (2026-12-06T11:45): template wrapper **inlines** pip+`jupyter-lab` (wamuStudio flags) **before** `boot_pre` / `/start.sh`; `boot_pre.sh` also starts Jupyter **first**.  
URL: `https://<podId>-8888.proxy.runpod.net/?token=wamu`

## Volume mount (known footgun)
<!-- created: 2026-12-06T09:56:00-08:00 -->
<!-- updated: 2026-12-06T09:57:00-08:00 -->
<!-- updated: 2026-12-10T11:30:00-08:00 — Community cannot mount global; prod LoRA push -->

| Storage | Path |
|---|---|
| Container disk (200 GB) | **`/workspace`** — keep (image `/ComfyUI` lives here) |
| Network / global volume | **`/mnt` only** (Secure). **Community cannot mount** a global volume. |

Console often pre-fills network/global volume path as **`/workspace`** — **change it to `/mnt` by hand every deploy** (Secure). Template persistent-path `/mnt` does **not** apply to global attach (confirmed 2026-12-06T11:28). Wrong path → Comfy has no `main.py`, `:8188` stuck Initializing. `boot_pre.sh` **exits 1** if that happens.

**Prefer LoRAs (Community):** push local `lora-training/loras/prod/{qwen,wan}` into **`/workspace/ComfyUI/models/loras/`** with `loras/prod/push_to_pod.ps1` after Comfy is up. Never require `/mnt/loras` on Community.

## Cred seed before `/start.sh` (known footgun)
<!-- created: 2026-12-06T11:25:00-08:00 -->

Template may seed ComfyUI-Login at **`/ComfyUI/login/PASSWORD` only**.  
**Never** `mkdir /workspace/ComfyUI` before `exec /start.sh` — image then skips the move and `rm -rf`s real `/ComfyUI` → no `main.py`.  
Copy-source `moem21s8xb` has empty `args` (no wrapper). Patched on `uqfngtcno5` 2026-12-06T11:25.

## Model downloads stuck
<!-- created: 2026-12-06T11:47:00-08:00 -->

Image `/start.sh` has a **stall watchdog** (`HF_DOWNLOAD_STALL_TIMEOUT`, default **300s**). If Xet/HF makes no size progress for that long it kills the download — looks “stuck”, leaves `*.lock` under `models/**/.cache`.

| Template env (uqfngtcno5) | Value |
|---|---|
| `HF_DOWNLOAD_STALL_TIMEOUT` | `900` |
| `HF_DOWNLOAD_TIMEOUT` | `45m` |
| `HF_XET_HIGH_PERFORMANCE` | `1` |
| `HF_HUB_ENABLE_HF_TRANSFER` | `0` (deprecated; hub warns) |
| `HF_HOME` / `HF_HUB_CACHE` | `/mnt/hf-cache` when volume mounted; else `/workspace/hf-cache` |

`boot_pre.sh` clears stale `*.lock`. If `/mnt` is **not** a real mount (Community / no volume), it overrides HF cache to **`/workspace/hf-cache`**. On Secure with global at `/mnt`, keep cache on the volume across pods. <!-- 2026-12-10T11:30:00-08:00 -->

## MCP / API `update-template` (known footgun)
<!-- created: 2026-12-06T11:30:00-08:00 -->
<!-- updated: 2026-12-07T13:33:00-08:00 — env-only PATCH also flips console path -->

**Any** `update-template` can reset Edit Template → Storage **Persistent storage mount path** from **`/mnt` → `/workspace`** — not just args. Seen args-only 2026-12-06T11:29; env-only (Kontext MODELS4) 2026-12-07T12:56. REST often still shows `mounts: {}` while the **console UI** flipped.

| Rule | |
|---|---|
| Prefer | Do **not** PATCH the template for one-offs — fix the live Pod instead |
| After any template PATCH | Open Edit Template → Storage and set path back to **`/mnt`** (size may stay 0) |
| Deploy | Global volume attach path is **not** inherited — set **`/mnt` by hand** every deploy |
| Never | Global vol or persistent path at **`/workspace`** (bricks Comfy move) |

Hard cursor rule: `.cursor/rules/runpod-template-mount.mdc`.
