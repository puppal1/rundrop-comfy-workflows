# created: 2026-12-06T09:35:00-08:00
# updated: 2026-12-06T09:35:00-08:00
"""Hub / Serverless smoke handler for WAN22 SVI + Flux Comfy template.

Real gens run on a Pod from template 50qjva6kfr (ls250824 Comfy image).
This handler exists so Runpod Hub can build/test the listing (200 OK).
"""
from __future__ import annotations

import runpod

PRODUCT = "wan22-svi-flux"
TEMPLATE_ID = "50qjva6kfr"


def handler(event: dict) -> dict:
    # updated: 2026-12-06T09:35:00-08:00
    inp = event.get("input") or {}
    action = str(inp.get("action") or "ping")
    if action == "ping":
        return {
            "ok": True,
            "product": PRODUCT,
            "template_id": TEMPLATE_ID,
            "action": "ping",
            "hint": "Deploy as Pod; Comfy :8188 admin/wamu, Jupyter :8888 wamu, Code-Server :9000 wamu",
        }
    return {
        "ok": True,
        "product": PRODUCT,
        "template_id": TEMPLATE_ID,
        "action": action,
        "echo": inp,
    }


runpod.serverless.start({"handler": handler})
