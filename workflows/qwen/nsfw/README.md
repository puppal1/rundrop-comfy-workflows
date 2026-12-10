# Qwen 2.1 NS / uncensored workflows
<!-- created: 2026-12-10T00:43:00-08:00 -->
<!-- updated: 2026-12-10T00:43:00-08:00 -->

## Ready graphs (Abiray — GGUF loaders)
<!-- 2026-12-10T00:43:00-08:00 -->

| File | Mode |
|---|---|
| `Qwen_Image_2.1_GGUF_Text2Image.json` | T2I |
| `Qwen_Image_2.1_GGUF_Image2Image_Edit.json` | I2I / Edit |

Source: [Abiray/Qwen-Image-2.1-GGUF](https://huggingface.co/Abiray/Qwen-Image-2.1-GGUF). Needs `ComfyUI-GGUF` custom node.

## Minimal NS on Hearmeman / `uqfngtcno5` (prefer this)
<!-- 2026-12-10T00:43:00-08:00 -->

Keep int8 DiT + VAE + Rekha LoRA. Swap **only TE**:

| Slot | File | HF |
|---|---|---|
| TE | `qwen3vl_8b_w4a8_heretic.safetensors` (~6.3 GB) | [pottokao/…Heretic-W4A8](https://huggingface.co/pottokao/Qwen-Image-2.1-Text-Encoder-Heretic-W4A8) |
| DiT (optional UC) | `qwen-image-2.1-UC-Q4_K_M.gguf` | Decomfy / UC GGUF packs |
| VAE | `qwen_image_2.1_vae_bf16` | stock |

`CLIPLoader` type `qwen_image` → pick Heretic file under `models/text_encoders/`.

## Pull Heretic TE (on Comfy pod)
<!-- 2026-12-10T00:43:00-08:00 -->

```bash
mkdir -p /ComfyUI/models/text_encoders /mnt/models/text_encoders
hf download pottokao/Qwen-Image-2.1-Text-Encoder-Heretic-W4A8 \
  qwen3vl_8b_w4a8_heretic.safetensors \
  --local-dir /mnt/models/text_encoders
cp -n /mnt/models/text_encoders/qwen3vl_8b_w4a8_heretic.safetensors \
  /ComfyUI/models/text_encoders/
```

Guides: [Decomfy UC](https://decomfy.com/qwen-image-2-1-uncensored-comfyui/) · [HoangYell](https://hoangyell.com/qwen-image-2-1-uncensored-comfyui/) · Rozenlaan heretic templates.
