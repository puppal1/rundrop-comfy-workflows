# Connect cheat-sheet — template `50qjva6kfr`
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:56:00-08:00 — port labels + Jupyter /lab note -->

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
https://<podId>-8888.proxy.runpod.net
https://<podId>-9000.proxy.runpod.net
https://<podId>-8675.proxy.runpod.net/
https://<podId>-8675.proxy.runpod.net/healthz
```

Also printed once at Pod boot (`[connect]` lines).

## Jupyter stuck Initializing
<!-- created: 2026-12-06T09:56:00-08:00 -->

Cause: helper ran `jupyter-lab lab` → cwd `/lab` missing → process dies.  
Fix in `pod/boot_pre.sh`: starts `jupyter-lab` with **no** trailing `lab` arg. Restart Pod after pull.

## Volume mount
<!-- created: 2026-12-06T09:56:00-08:00 -->

On this image `/ComfyUI` → `/workspace/ComfyUI`. Mount global volume at **`/mnt`**, never `/workspace`, or Comfy has no `main.py`.
