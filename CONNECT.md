# Connect cheat-sheet — template `50qjva6kfr`
<!-- created: 2026-12-06T09:45:00-08:00 -->
<!-- updated: 2026-12-06T09:45:00-08:00 -->

Pod id is only known to whoever spun the Pod. Do not paste proxy URLs in public chats.

| Port | Service | Creds |
|---|---|---|
| **8188** | ComfyUI `/login` | user **`admin`** / password **`wamu`** |
| **8888** | JupyterLab | token **`wamu`** |
| **9000** | Code-Server | password **`wamu`** |
| **8675** | Pack panel (health + this sheet) | open URL (no extra login) |

```text
https://<podId>-8188.proxy.runpod.net/login
https://<podId>-8888.proxy.runpod.net
https://<podId>-9000.proxy.runpod.net
https://<podId>-8675.proxy.runpod.net/
https://<podId>-8675.proxy.runpod.net/healthz
```

Also printed once at Pod boot (`[connect]` lines).
