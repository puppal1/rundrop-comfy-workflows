# Qwen-Image 2.1 · Heretic — locked use cases
<!-- created: 2026-12-10T10:09:00-08:00 -->
<!-- updated: 2026-12-10T12:15:00-08:00 — full copy-prompt blocks per case -->

**Stack:** Heretic TE + Qwen-Image **2.1** DiT + rekha LoRA (**s3000** best). **HOLD Edit-2511.**  
**Trio WFs** cover T2I / single I2I / dual I2I. Pick WF by case — don’t invent a fourth graph unless refs >2 need a dedicated slot.

**Policy:** prefer **T2I regen or Heretic I2I instruction** over masked inpaint. Height/hips/bust → **numeric dims on Qwen**. One job per run. <!-- 2026-12-10T10:53:00-08:00 -->

| File | Mode |
|---|---|
| `qwen21_heretic_t2i_ui.json` | Text → image |
| `qwen21_heretic_i2i_single_ui.json` | One still edit (`image_1`) |
| `qwen21_heretic_i2i_dual_ui.json` | Dual-ref (`image_1` canvas · `image_2` ref) |
| `../nsfw/qwen21_nsf_edit_heretic_s600_ui.json` | NSF anatomy / tent display (same Heretic stack) |

Shared knobs: euler · simple · **cfg 1** · **25** (35–40 hard ID) · strength_clip **0** · PE/Turbo/Lightning **off** for ID. CFG1 → bans in **positive**. Refs in prompt: **`<image1>`** / **`<image2>`** (Comfy official). Recipe: [`../PROMPT_CARD.md`](../PROMPT_CARD.md).

**Copy tips:** each prompt below is its own fenced block — click the block / use editor copy. Don’t copy the heading line. <!-- 2026-12-10T12:15:00-08:00 -->

---

## Use-case matrix (quick)
<!-- created: 2026-12-10T10:51:00-08:00 -->

| # | Case | WF |
|---|---|---|
| 1 | ID T2I | `t2i` |
| 2 | Anatomy ♀/♂ growth/display | `t2i` / `i2i_single` · NSF tent |
| 3 | Deblur | `i2i_single` |
| 4 | ID + blur restore | `i2i_dual` |
| 5 | Other-person (him) ID | `i2i_dual` |
| 6 | Shirt-off no bleach | `i2i_single` |
| 7 | Bindi / sindoor scrub | `i2i_single` |
| 8 | Outfit / saree color, ID hold | `i2i_single` |
| 9 | Height differential | `t2i` or `i2i_single` |
| 10 | Tent / bulge fabric | NSF / `i2i_single` |
| 11 | Hands / fingers / grip | `i2i_single` |
| 12 | Pose hold + face fix | `i2i_dual` (= #4) |
| 13 | Wardrobe continuity | `i2i_dual` |
| 14 | Expression lock | `i2i_single` |
| 15 | Framing / face camera | `t2i` or `i2i_single` |
| 16 | No extras | any (pos ban) |
| 17 | Both IDs | `#4` then `#5` |
| 18 | Mid-vid still bridge | `i2i_single` or `i2i_dual` |

---

## COPY PROMPTS
<!-- created: 2026-12-10T12:15:00-08:00 -->

### #1 ID T2I · WF `t2i`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, tall 5'10", bust 34D, hips 42 inches, waist-up, soft beauty light, sharp focus, natural skin texture, no bindi, no sindoor, single subject only
```

### #2a Anatomy I2I (her) · WF `i2i_single` · `image_1`=still
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Keep face, hair, pose, framing, lighting, outfit style. Change only body to bust 34D, hips 42 inches, fuller mature figure. Sharp focus, natural skin. Leave the rest unchanged.
```

### #2b Anatomy T2I (her) · WF `t2i`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, full-body head-to-toe, cream saree with rust-gold border, maroon blouse, soft indoor light, sharp focus, natural skin texture, no bindi, no sindoor, single subject only
```

### #3 Deblur · WF `i2i_single` · `image_1`=soft frame
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Deblur face and skin. Keep identity, pose, clothes, framing, lighting unchanged. Sharp focus, crisp facial detail, clear skin texture, no motion blur. Leave the rest unchanged.
```

### #4 ID + deblur (Rekha) · WF `i2i_dual` · `image_1`=blurry · `image_2`=sharp seed
<!-- 2026-12-10T12:15:00-08:00 -->

```text
<image1> is the edit target (keep pose, clothes, framing, lighting). <image2> is the identity reference. Rebuild faces and skin in <image1> to match <image2> exactly — rekha_1996. Deblur. Do not change the act or camera.
```

### #5 Other person (him) · WF `i2i_dual` · `image_1`=couple · `image_2`=his plate
<!-- 2026-12-10T12:15:00-08:00 -->

```text
<image1> is the couple frame (keep her face, pose, clothes, framing). <image2> is the man's identity reference. Restore only the man's face and dark brown skin in <image1> to match <image2>. Deblur. Leave her identity and the act unchanged.
```

### #6 Shirt-off / no bleach · WF `i2i_single` · `image_1`=clothed dual
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Remove his shirt. Keep the same dark brown skin on his bare chest matching his face and hands, soft heavy belly, same face and height. Keep her unchanged. No pale chest, no thin torso, no Caucasian skin. Leave the rest unchanged.
```

### #7 Bindi / sindoor scrub · WF `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Remove bindi and sindoor from her forehead and hair parting. Keep face, hair, pose, clothes, framing, lighting unchanged. Clean forehead, no red marks. Leave the rest unchanged.
```

### #8 Outfit / saree color · WF `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Change her outfit to a maroon sleeveless blouse and cream saree with rust-gold border. Keep her face, hair, body, pose, framing, and the man unchanged. Leave the rest unchanged.
```

### #9a Height T2I · WF `t2i`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10" tall woman, bust 34D, hips 42 inches, standing next to a 5'4" short stocky dark-skinned man, his head at her shoulder line, full-body head-to-toe, both feet on floor, soft indoor light, sharp focus, no bindi, no sindoor, single pair only
```

### #9b Height I2I · WF `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Make her 5'10" and him 5'4" with his head at her shoulder line. Keep both faces, outfits, and room. Full-body, both feet visible. Leave the rest unchanged.
```

### #10 Tent / bulge · WF NSF or `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1>. Keep faces, pose, framing. White cotton briefs stay on with a large erect fabric tent, skin-toned shadow under the fabric, not white shaft, not plastic. Leave the rest unchanged.
```

### #11 Hands / grip · WF `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Fix hands and fingers only — natural five fingers, clear grip, no fused fingers, no warped hands. Keep faces, bodies, clothes, pose intent, framing, lighting unchanged. Leave the rest unchanged.
```

### #12 Pose hold + face fix · WF `i2i_dual` (same as #4)
<!-- 2026-12-10T12:15:00-08:00 -->

```text
<image1> is the edit target (keep pose, clothes, framing, lighting, act). <image2> is the identity reference. Rebuild faces and skin in <image1> to match <image2> exactly — rekha_1996. Deblur. Do not change the act or camera.
```

### #13 Wardrobe continuity · WF `i2i_dual` · `image_2`=good wardrobe frame
<!-- 2026-12-10T12:15:00-08:00 -->

```text
<image1> is the current frame (keep pose, faces, framing, lighting). <image2> is the wardrobe reference. Match clothes and colors in <image1> to <image2>. Do not change faces or the act. Leave the rest unchanged.
```

### #14 Expression lock · WF `i2i_single`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Change only her expression to half-lidded hesitant conflicted eyes and slightly parted lips. Keep face identity, hair, pose, clothes, framing, lighting unchanged. Leave the rest unchanged.
```

### #15 Framing / face camera · WF `i2i_single` or redo `t2i`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Turn her to a three-quarter front view facing the camera / facing him so both faces are visible. Keep identities, outfits, height difference, and room. Not back to camera. Leave the rest unchanged.
```

### #16 No extras (paste into any positive)
<!-- 2026-12-10T12:15:00-08:00 -->

```text
single pair only, no extra people, no crowd, no third person
```

### #17 Both IDs
<!-- 2026-12-10T12:15:00-08:00 -->

Run **#4** (her) then **#5** (him). Do not combine in one pass.

### #18 Mid-vid still bridge · WF `i2i_dual`
<!-- 2026-12-10T12:15:00-08:00 -->

```text
<image1> is the Wan last frame (keep pose, clothes, framing, lighting, act). <image2> is the sharp identity seed. Rebuild faces and skin in <image1> to match <image2>. Deblur. Do not change the act or camera. Ready as next Wan start frame.
```

### Anti-blur tail (append to any positive when CFG=1)
<!-- 2026-12-10T12:15:00-08:00 -->

```text
sharp focus, crisp facial detail, clear skin texture, no motion blur, steady facial features
```

### Neg reminder (only if CFG > 1)
<!-- 2026-12-10T12:15:00-08:00 -->

```text
blurry, blurry face, soft focus, out of focus, motion blur, smeared face, low detail face, bindi, sindoor, identity drift, pale chest, Caucasian torso, extra people
```

---

## Weights & folder layout
<!-- 2026-12-10T10:09:00-08:00 -->

| Slot | Folder | What to use |
|---|---|---|
| Diffusion | `models/diffusion_models/` | Qwen-Image-2.1 int8_convrot / bf16 |
| TE (**Heretic**) | `models/text_encoders/` | `qwen3vl_8b_w4a8_heretic.safetensors` (fp8/bf16 OK) |
| VAE | `models/vae/` | `qwen_image_2.1_vae_bf16` |
| Char LoRA | `models/loras/` | `rx_qwen21_v3_idonly_3k_…_000003000` / final · clip **0** <!-- 2026-12-10T11:17:00-08:00 --> |

## Heretic gotchas
<!-- 2026-12-10T10:09:00-08:00 -->

- GGUF TE without `mmproj` → silent ID fail — prefer safetensors.
- Heretic ≠ PE-Heretic (PE only rewrites prompts).
- Ablation ≠ zero drift — tweak wording before raising CFG.

## Rebuild
<!-- 2026-12-10T10:09:00-08:00 -->

```bash
python lora-training/workflows/qwen/heretic/_build_heretic_wfs.py
```
