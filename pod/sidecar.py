#!/usr/bin/env python3
# created: 2026-12-06T09:45:00-08:00
# updated: 2026-12-06T09:56:00-08:00 — labeled Connect services table
# updated: 2026-12-10T22:18:00-08:00 — Qwen+Wan checks only; drop Flux/ae.safetensors/Krea
# updated: 2026-12-13T07:13:00-08:00 — Flux Dev/ae optional again; Krea forbidden
"""Thin pack panel on :8675 — healthz + connect cheat-sheet (stdlib only)."""
from __future__ import annotations

import json
import os
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

PORT = int(os.environ.get("PACK_PANEL_PORT", "8675"))
POD_ID = os.environ.get("RUNPOD_POD_ID", "<podId>")
COMFY_USER = os.environ.get("COMFYUI_USERNAME", "admin")
COMFY_PASS = os.environ.get("COMFYUI_PASSWORD", "wamu")
JUPYTER = os.environ.get("JUPYTER_PASSWORD", "wamu")
CODE_PW = os.environ.get("PASSWORD", "wamu")

# updated: 2026-12-10T22:18:00-08:00 — Qwen 2.1 + Wan only (no Flux/Krea/ae.safetensors)
# updated: 2026-12-11T14:26:00-08:00 — Flux Dev/Kontext/ae optional; Krea still forbidden
MODEL_CHECKS = [
    "models/diffusion_models/split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors",
    "models/diffusion_models/qwen_image_2.1_int8_convrot.safetensors",
    "models/vae/split_files/vae/qwen_image_2.1_vae_bf16.safetensors",
    "models/vae/qwen_image_2.1_vae_bf16.safetensors",
    "models/diffusion_models/wan2.2_i2v_A14b_high_noise_lightx2v.safetensors",
    "models/diffusion_models/wan2.2_i2v_A14b_low_noise_lightx2v.safetensors",
    "models/vae/Wan2_1_VAE_fp32.safetensors",
    "models/diffusion_models/flux1-dev-fp8.safetensors",
    "models/vae/ae.safetensors",
    "models/text_encoders/clip_l.safetensors",
    "models/text_encoders/t5xxl_fp8_e4m3fn.safetensors",
]

# Krea only — Flux Dev/ae are wanted again.
# created: 2026-12-10T22:18:00-08:00
# updated: 2026-12-11T14:26:00-08:00
FORBIDDEN_CHECKS = [
    "models/diffusion_models/flux1-krea-dev.safetensors",
    "models/diffusion_models/flux1-krea-dev_fp8_scaled.safetensors",
]


def comfy_roots() -> list[Path]:
    roots = []
    for p in (Path("/workspace/ComfyUI"), Path("/ComfyUI")):
        if p.is_dir():
            roots.append(p)
    return roots or [Path("/workspace/ComfyUI")]


def check_comfy_http() -> dict:
    try:
        req = urllib.request.Request("http://127.0.0.1:8188/", method="GET")
        with urllib.request.urlopen(req, timeout=2) as resp:
            return {"ok": True, "http": resp.status}
    except Exception as e:
        return {"ok": False, "error": str(e)[:200]}


def _first_hit(rel: str, roots: list[Path]) -> str | None:
    for root in roots:
        cand = root / rel
        if cand.is_file():
            return str(cand)
    return None


def check_models() -> dict:
    # updated: 2026-12-10T22:18:00-08:00 — Qwen DiT/VAE OR Wan pair is enough for ok
    roots = comfy_roots()
    found = {}
    for rel in MODEL_CHECKS:
        found[rel] = _first_hit(rel, roots)

    qwen_dit = bool(
        found.get("models/diffusion_models/split_files/diffusion_models/qwen_image_2.1_int8_convrot.safetensors")
        or found.get("models/diffusion_models/qwen_image_2.1_int8_convrot.safetensors")
    )
    qwen_vae = bool(
        found.get("models/vae/split_files/vae/qwen_image_2.1_vae_bf16.safetensors")
        or found.get("models/vae/qwen_image_2.1_vae_bf16.safetensors")
    )
    wan_ok = bool(
        found.get("models/diffusion_models/wan2.2_i2v_A14b_high_noise_lightx2v.safetensors")
        and found.get("models/diffusion_models/wan2.2_i2v_A14b_low_noise_lightx2v.safetensors")
        and found.get("models/vae/Wan2_1_VAE_fp32.safetensors")
    )

    forbidden = {}
    forbidden_hit = []
    for rel in FORBIDDEN_CHECKS:
        hit = _first_hit(rel, roots)
        forbidden[rel] = hit
        if hit:
            forbidden_hit.append(rel)

    flux_ok = bool(
        found.get("models/diffusion_models/flux1-dev-fp8.safetensors")
        and found.get("models/vae/ae.safetensors")
        and found.get("models/text_encoders/clip_l.safetensors")
        and found.get("models/text_encoders/t5xxl_fp8_e4m3fn.safetensors")
    )
    core_ok = (qwen_dit and qwen_vae) or wan_ok or flux_ok
    return {
        "ok": core_ok and not forbidden_hit,
        "qwen_ok": qwen_dit and qwen_vae,
        "wan_ok": wan_ok,
        "flux_ok": flux_ok,
        "found": found,
        "forbidden": forbidden,
        "forbidden_present": forbidden_hit,
        "missing_note": "ok if Qwen DiT+VAE or Wan pair+VAE or Flux Dev+ae+CLIP/T5; Krea must be absent",
    }


def connect_payload() -> dict:
    # updated: 2026-12-06T09:56:00-08:00
    # updated: 2026-12-10T22:18:00-08:00 — product rename; template uqfngtcno5
    base = f"https://{POD_ID}-{{port}}.proxy.runpod.net"
    return {
        "product": "wan22-svi-qwen-pack",
        "pod_id": POD_ID,
        "note": "Runpod Connect may show unlabeled HTTP Service — use services[].label",
        "services": [
            {
                "port": 8188,
                "label": "ComfyUI",
                "console": "HTTP Service",
                "url": base.format(port=8188) + "/login",
                "user": COMFY_USER,
                "password": COMFY_PASS,
            },
            {
                "port": 8888,
                "label": "JupyterLab",
                "console": "Jupyter Lab",
                "url": base.format(port=8888),
                "token": JUPYTER,
            },
            {
                "port": 9000,
                "label": "Code-Server",
                "console": "HTTP Service",
                "url": base.format(port=9000),
                "password": CODE_PW,
            },
            {
                "port": PORT,
                "label": "Pack panel",
                "console": "HTTP Service",
                "url": base.format(port=PORT) + "/",
                "healthz": base.format(port=PORT) + "/healthz",
            },
        ],
        "creds": {
            "comfy": {"user": COMFY_USER, "password": COMFY_PASS, "port": 8188},
            "jupyter": {"token": JUPYTER, "port": 8888},
            "code_server": {"password": CODE_PW, "port": 9000},
            "pack_panel": {"port": PORT},
        },
        "urls": {
            "comfy_login": base.format(port=8188) + "/login",
            "jupyter": base.format(port=8888),
            "code_server": base.format(port=9000),
            "pack_panel": base.format(port=PORT) + "/",
            "healthz": base.format(port=PORT) + "/healthz",
        },
        "docs": [
            "CONNECT.md",
            "DURATION.md",
            "LORA_NOTES.md",
            "THIRD_PARTY.md",
            "TEMPLATE_uqfngtcno5.md",
        ],
    }


HTML = """<!doctype html>
<html><head><meta charset=utf-8><title>SVI+Qwen pack</title>
<style>
body{font-family:ui-sans-serif,system-ui,sans-serif;max-width:52rem;margin:2rem auto;padding:0 1rem;line-height:1.45}
code,pre{background:#f4f4f5;padding:.1rem .35rem;border-radius:4px}
pre{padding:1rem;overflow:auto}
table{border-collapse:collapse;width:100%;margin:.75rem 0}
td,th{border:1px solid #ddd;padding:.4rem .6rem;text-align:left}
.muted{color:#666;font-size:.9rem}
</style></head><body>
<h1>WAN22 SVI + Qwen pack</h1>
<p>Operator panel for template <code>uqfngtcno5</code> (no Flux / no Krea / no <code>ae.safetensors</code>). Pod id stays private to who spun it.</p>
<p class="muted">Console often shows unlabeled <b>HTTP Service</b> — real names below.</p>
<h2>Connect</h2>
<table>
<thead><tr><th>Port</th><th>Label</th><th>Console shows</th><th>URL / creds</th></tr></thead>
<tbody id="svc"></tbody>
</table>
<h2>Health</h2>
<pre id="health">loading…</pre>
<script>
fetch('/api/connect').then(r=>r.json()).then(j=>{
  const tb=document.getElementById('svc');
  (j.services||[]).forEach(s=>{
    const cred=s.user?('user '+s.user+' / '+s.password):(s.token?('token '+s.token):(s.password?('password '+s.password):'open'));
    const tr=document.createElement('tr');
    tr.innerHTML='<td><b>'+s.port+'</b></td><td>'+s.label+'</td><td>'+s.console+'</td><td><a href="'+s.url+'">'+s.url+'</a><br><code>'+cred+'</code></td>';
    tb.appendChild(tr);
  });
});
fetch('/healthz').then(r=>r.json()).then(j=>{
  document.getElementById('health').textContent = JSON.stringify(j,null,2);
});
</script>
</body></html>
"""


class Handler(BaseHTTPRequestHandler):
    def log_message(self, fmt: str, *args) -> None:
        return

    def _send(self, code: int, body: bytes, ctype: str) -> None:
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self) -> None:  # noqa: N802
        path = self.path.split("?", 1)[0]
        if path in ("/", "/index.html"):
            self._send(200, HTML.encode(), "text/html; charset=utf-8")
            return
        if path == "/api/connect":
            body = json.dumps(connect_payload(), indent=2).encode()
            self._send(200, body, "application/json")
            return
        if path == "/healthz":
            comfy = check_comfy_http()
            models = check_models()
            payload = {
                "ok": bool(comfy.get("ok")) and bool(models.get("ok")),
                "product": "wan22-svi-qwen-pack",
                "comfy": comfy,
                "models": models,
            }
            self._send(200 if payload["ok"] else 503, json.dumps(payload, indent=2).encode(), "application/json")
            return
        self._send(404, b'{"error":"not found"}\n', "application/json")


def main() -> None:
    # updated: 2026-12-06T09:45:00-08:00
    # updated: 2026-12-10T22:18:00-08:00
    server = ThreadingHTTPServer(("0.0.0.0", PORT), Handler)
    print(f"[pack-panel] listening :{PORT} healthz=/healthz", flush=True)
    server.serve_forever()


if __name__ == "__main__":
    main()
