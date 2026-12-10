# created: 2026-12-10T10:09:00-08:00
# updated: 2026-12-10T10:09:00-08:00 — build 3 Heretic WFs (T2I / single I2I / dual I2I)
"""Build Heretic-backed Qwen-Image-2.1 workflows from local templates."""
from __future__ import annotations

import copy
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent
QWEN = ROOT.parent
NSFW = QWEN / "nsfw"

HERETIC_TE = "qwen3vl_8b_w4a8_heretic.safetensors"
# Prefer fp8/bf16 safetensors on fat VRAM; W4A8 matches uqfngtcno5 boot_pre
HERETIC_TE_ALT = "qwen3vl_8b_fp8_heretic.safetensors"
DIT = "qwen_image_2.1_int8_convrot.safetensors"
VAE = "qwen_image_2.1_vae_bf16.safetensors"
LORA = "rx_qwen21_v3_idonly_3k_20261210_000000600.safetensors"

T2I_PROMPT = (
    "rekha_1996, mid-50s Indian woman, fair skin, dark wavy hair, clear face, "
    "waist-up studio portrait, soft beauty light, natural skin texture, sharp focus, "
    "maroon sleeveless top, no bindi, no sindoor. "
    "Photorealistic, single subject, fixed camera."
)
T2I_NEG = (
    "plastic skin, bindi, sindoor, blurry face, deformed hands, extra people, "
    "low quality, bad anatomy, oversmooth skin"
)

SINGLE_PROMPT = (
    "Edit <image1> only. Keep the same person identity, face geometry, hair, "
    "body proportions, pose, framing, and lighting. "
    "Deblur the face and skin. Leave the rest unchanged. "
    "rekha_1996, sharp focus, natural skin texture, no bindi, no sindoor."
)
SINGLE_NEG = (
    "identity drift, different face, blurry face, plastic skin, bindi, sindoor, "
    "extra limbs, clothes change, pose change"
)

DUAL_PROMPT = (
    "<image1> is the edit target (current frame — keep pose, clothes, framing, lighting). "
    "<image2> is the identity reference (sharp faces/skin). "
    "Rebuild <image1> so faces and skin match <image2> exactly — same woman identity. "
    "Deblur. Do not change the act, wardrobe, or camera. "
    "rekha_1996, sharp focus, natural skin texture, no bindi, no sindoor."
)
DUAL_NEG = (
    "identity drift, face swap, blurry face, plastic skin, bindi, sindoor, "
    "pose change, outfit change, framing change, extra people"
)


def _set_named(n: dict, **kwargs) -> None:
    named = n.setdefault("widgets_values_named", {})
    if isinstance(named, dict):
        named.update(kwargs)


def build_t2i() -> dict:
    src = QWEN / "qwen-image21_rekha_1996_s1200_ui.json"
    wf = json.loads(src.read_text(encoding="utf-8"))
    note = (
        "## Qwen 2.1 T2I · Heretic\n"
        "<!-- created: 2026-12-10T10:09:00-08:00 -->\n\n"
        "- **TE:** Heretic W4A8 (alt: fp8/bf16 safetensors — avoid GGUF without mmproj)\n"
        "- **DiT/VAE:** int8_convrot + `qwen_image_2.1_vae_bf16`\n"
        "- **LoRA:** s600 @ 1.0 / strength_clip **0** (interim preferred)\n"
        "- **Path:** euler · simple · **cfg 1** · **25** steps · seed 4821 fixed\n"
        "- CFG1 → negative ignored; put bans in **positive**\n"
        "- Off for ID dial-in: Turbo/Lightning LoRA, PE rewrite\n"
        "- Bump steps **35–40** if face/outfit slips on hard turns\n"
        "- Res ~2 MP (1024–2048, ×32). See `heretic/README.md`\n"
    )
    # inject markdown note as first node clone of SaveImage-less text — reuse CLIPTextEncode style via MarkdownNote if absent: use a Note-like SaveImage title on empty — actually add Primitive/Markdown if type exists; else stash in extra
    for n in wf["nodes"]:
        t = n.get("type")
        if t == "CLIPLoader":
            n["widgets_values"] = [HERETIC_TE, "qwen_image", "default"]
            _set_named(n, clip_name=HERETIC_TE, type="qwen_image", device="default")
            mods = n.get("properties", {}).get("models")
            if isinstance(mods, list) and mods:
                mods[0] = {
                    "name": HERETIC_TE,
                    "url": "https://huggingface.co/pottokao/Qwen-Image-2.1-Text-Encoder-Heretic-W4A8/resolve/main/qwen3vl_8b_w4a8_heretic.safetensors",
                    "directory": "text_encoders",
                }
        elif t == "UNETLoader":
            # keep int8 path; also allow bare name for non-split layouts
            unet = n["widgets_values"][0]
            if "qwen_image_2.1" in str(unet):
                pass  # keep split_files path if present
            _set_named(n, unet_name=n["widgets_values"][0], weight_dtype="default")
        elif t == "LoraLoader":
            n["widgets_values"] = [LORA, 1.0, 0.0]
            _set_named(n, lora_name=LORA, strength_model=1.0, strength_clip=0.0)
        elif t == "KSampler":
            n["widgets_values"] = [4821, "fixed", 25, 1.0, "euler", "simple", 1]
            _set_named(
                n,
                seed=4821,
                control_after_generate="fixed",
                steps=25,
                cfg=1.0,
                sampler_name="euler",
                scheduler="simple",
                denoise=1,
            )
        elif t == "CLIPTextEncode":
            text = (n.get("widgets_values") or [""])[0]
            # heuristic: longer = positive
            if "rekha_1996" in text or len(text) > 200:
                n["widgets_values"] = [T2I_PROMPT]
                _set_named(n, text=T2I_PROMPT)
            else:
                n["widgets_values"] = [T2I_NEG]
                _set_named(n, text=T2I_NEG)
        elif t == "EmptySD3LatentImage":
            # ~1MP default; bump comment in README for 2K
            w = n.get("widgets_values") or [1024, 1024, 1]
            if len(w) >= 2:
                w[0], w[1] = 1024, 1024
            n["widgets_values"] = w
        elif t == "SaveImage":
            n["widgets_values"] = ["qwen21_heretic_t2i"]
            _set_named(n, filename_prefix="qwen21_heretic_t2i")

    wf["extra"] = wf.get("extra") or {}
    wf["extra"]["ds_notes"] = note
    wf["id"] = "qwen21-heretic-t2i-20261210"
    return wf


def _patch_edit(src_name: str, *, title: str, prompt: str, neg: str, dual: bool) -> dict:
    src = NSFW / "qwen21_nsf_edit_heretic_s600_ui.json"
    wf = json.loads(src.read_text(encoding="utf-8"))

    note = (
        f"## {title}\n"
        "<!-- created: 2026-12-10T10:09:00-08:00 -->\n\n"
        f"- **Mode:** {'dual-ref I2I' if dual else 'single-input I2I'}\n"
        "- **TE:** Heretic W4A8 · **DiT:** int8 · **VAE:** qwen_image_2.1_vae_bf16\n"
        f"- **LoRA:** `{LORA}` @ 1.0\n"
        "- **Path:** euler · simple · **cfg 1** · **25** (35–40 if ID slips)\n"
        "- `image_1` = edit target / canvas (`resolution` 0)\n"
        + (
            "- `image_2` = sharp ID seed · prompt uses `<image1>` / `<image2>`\n"
            if dual
            else "- Only `image_1` required · optional extra refs unused\n"
        )
        + "- PE rewrite **off** for ID work · Turbo/Lightning **off** while dialing likeness\n"
        "- CFG1 → put restrictions in **positive**\n"
        "- See `heretic/README.md`\n"
    )

    for n in wf.get("nodes", []):
        if n.get("type") == "MarkdownNote" or n.get("type") == "Note":
            if "widgets_values" in n:
                n["widgets_values"] = [note]
            _set_named(n, text=note)
        # outer subgraph instance
        if n.get("type") == "bc1c967a-7f6a-4be9-a372-dad16e4f28e3":
            w = n.get("widgets_values")
            if isinstance(w, list) and len(w) >= 14:
                w[1] = prompt
                w[2] = neg
                w[3] = 1.0  # cfg
                w[4] = 25
                w[8] = "euler"
                w[9] = "simple"
                for i, val in enumerate(w):
                    if isinstance(val, str) and "qwen3vl_8b" in val and "heretic" not in val:
                        w[i] = HERETIC_TE
                    if isinstance(val, str) and val.endswith("heretic.safetensors"):
                        w[i] = HERETIC_TE
                n["widgets_values"] = w
            named = n.get("widgets_values_named")
            if isinstance(named, dict):
                named["prompt"] = prompt
                named["negative_prompt"] = neg
                named["cfg"] = 1.0
                named["steps"] = 25
                named["scheduler"] = "euler"
                named["scheduler_1"] = "simple"
                named["clip_name"] = HERETIC_TE
            n["title"] = title

        if n.get("type") == "SaveImage":
            prefix = "qwen21_heretic_i2i_dual" if dual else "qwen21_heretic_i2i_single"
            if isinstance(n.get("widgets_values"), list) and n["widgets_values"]:
                n["widgets_values"][0] = prefix
            _set_named(n, filename_prefix=prefix)

    # inner subgraph: cfg/sampler + heretic + keep LoRA
    for sg in (wf.get("definitions") or {}).get("subgraphs") or []:
        for n in sg.get("nodes") or []:
            if n.get("type") == "CLIPLoader":
                w = n.get("widgets_values") or []
                if w:
                    w[0] = HERETIC_TE
                    n["widgets_values"] = w
                _set_named(n, clip_name=HERETIC_TE)
            if n.get("type") == "KSampler":
                w = n.get("widgets_values")
                named = n.get("widgets_values_named")
                if isinstance(named, dict):
                    named["cfg"] = 1.0
                    named["steps"] = 25
                    named["sampler_name"] = "euler"
                    named["scheduler"] = "simple"
                if isinstance(w, list) and len(w) >= 6:
                    # common layout: seed, ctrl, steps, cfg, sampler, scheduler, denoise
                    if isinstance(w[2], int):
                        w[2] = 25
                    if isinstance(w[3], (int, float)):
                        w[3] = 1.0
                    if isinstance(w[4], str):
                        w[4] = "euler"
                    if isinstance(w[5], str):
                        w[5] = "simple"
                    n["widgets_values"] = w
            if n.get("type") == "LoraLoaderModelOnly":
                w = n.get("widgets_values") or []
                if w:
                    w[0] = LORA
                    if len(w) > 1:
                        w[1] = 1.0
                    n["widgets_values"] = w
                _set_named(n, lora_name=LORA, strength_model=1.0)
                n["title"] = "Rekha LoRA s600"

    wf["extra"] = wf.get("extra") or {}
    wf["extra"]["ds_notes"] = note
    wf["id"] = "qwen21-heretic-i2i-dual-20261210" if dual else "qwen21-heretic-i2i-single-20261210"
    return wf


def main() -> None:
    out = {
        "qwen21_heretic_t2i_ui.json": build_t2i(),
        "qwen21_heretic_i2i_single_ui.json": _patch_edit(
            "single",
            title="Qwen21 Heretic · single I2I edit",
            prompt=SINGLE_PROMPT,
            neg=SINGLE_NEG,
            dual=False,
        ),
        "qwen21_heretic_i2i_dual_ui.json": _patch_edit(
            "dual",
            title="Qwen21 Heretic · dual I2I ID restore",
            prompt=DUAL_PROMPT,
            neg=DUAL_NEG,
            dual=True,
        ),
    }
    for name, wf in out.items():
        path = ROOT / name
        path.write_text(json.dumps(wf, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print("wrote", path.name, "nodes=", len(wf.get("nodes", [])))


if __name__ == "__main__":
    main()
