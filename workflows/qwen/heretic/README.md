# Qwen-Image 2.1 · Heretic — locked use cases
<!-- created: 2026-12-10T10:09:00-08:00 -->
<!-- updated: 2026-12-10T12:50:00-08:00 — T2I mush = wrong TE node, not denoise -->

**Stack:** Heretic TE + Qwen-Image **2.1** DiT + rekha LoRA (**s3000** best). **HOLD Edit-2511.**  
**Trio WFs** cover T2I / single I2I / dual I2I. Pick WF by case — don’t invent a fourth graph unless refs >2 need a dedicated slot.

**Policy:** prefer **T2I regen or Heretic I2I instruction** over masked inpaint. Height/hips/bust → **numeric dims on Qwen**. One job per run. <!-- 2026-12-10T10:53:00-08:00 -->

### T2I mush ≠ skipped denoise (2026-12-10)
<!-- created: 2026-12-10T12:50:00-08:00 -->

Mushy / melted gens with **denoise=1** on `qwen21_heretic_t2i_ui` were from dual **`CLIPTextEncode`** (wrong TE path), not low denoise. Fix: **`TextEncodeQwenImage21`** → pos/neg into KSampler; **`EmptySD3LatentImage`** still owns WxH (TE latent unused). Reload WF · cfg **1** · **25** · euler/simple.

### Framing / latent findings (2026-12-10)
<!-- created: 2026-12-10T12:25:00-08:00 -->

| Do | Don’t |
|---|---|
| **One** framing only: `waist-up` **or** full-body — never both | `waist-up` + `full-body head-to-toe` (Qwen keeps the tight crop) |
| Full-body latent = **portrait** 3:4 e.g. `1792×2400` / `1536×2048` | Landscape **4:3** `2400×1792` for solo full-length (legs vanish) |
| Full-body pos: `camera pulled back`, `wide shot`, `feet visible at bottom` | Rely on “full-body” alone — Rekha LoRA is waist-up heavy → portrait bias |
| If still MCU: LoRA **0.75–0.85** or no-LoRA body plate → `#4` ID restore | Lock a portrait seed and expect legs to appear |
| CFG1: put crop bans in **positive** | Expect neg `close-up` to work at CFG 1 |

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
| 1 | ID T2I solo | `t2i` — **#1a** waist-up or **#1b** full-body (not both) |
| 1d | ID T2I **dual** (her + him) | `t2i` — **#1c** waist-up · **#1d** full-body · **#1e** lean <!-- 2026-12-10T12:27:00-08:00 --> |
| 1n | Dual T2I **NSF** smokes | `t2i` or NSF WF — **#1f** tent · **#1g** tent caress · **#1h** bare brown caress · **#1i** missionary <!-- 2026-12-10T12:28:00-08:00 --> |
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
<!-- updated: 2026-12-10T12:25:00-08:00 — waist-up vs full-body split; camera pull-back -->

### #1a ID T2I waist-up · WF `t2i`
<!-- 2026-12-10T12:25:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, waist-up portrait, soft beauty light, sharp focus, natural skin texture, no bindi, no sindoor, single subject only
```

### #1b ID T2I full-body · WF `t2i` · latent **1792×2400** · no `waist-up`
<!-- 2026-12-10T12:25:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, full-length photograph, camera pulled back, wide shot, entire figure head to feet in frame, feet visible at bottom, standing in open space, soft beauty light, sharp focus, natural skin texture, no bindi, no sindoor, single subject only, no close-up, no portrait crop, no cropped legs
```

### #1c Dual T2I waist-up · WF `t2i` · Rekha first
<!-- created: 2026-12-10T12:27:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, waist-up, maroon sleeveless blouse, cream saree with rust-gold border, standing close to a 5'4" short stocky middle-aged South Asian man, dark brown skin, grey hair, soft heavy belly, navy shirt, his head at her shoulder line, both faces visible, soft indoor light, sharp focus, natural skin texture, no bindi, no sindoor, single pair only
```

### #1d Dual T2I full-body · WF `t2i` · latent **1792×2400** · no `waist-up`
<!-- created: 2026-12-10T12:27:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10" tall woman, bust 34D, hips 42 inches, maroon sleeveless blouse, cream saree with rust-gold border, standing next to a 5'4" short stocky middle-aged South Asian man, dark brown skin, grey hair, soft heavy belly, navy shirt, charcoal jeans, his head at her shoulder line, full-length photograph, camera pulled back, wide shot, both entire figures head to feet in frame, both feet visible at bottom, hotel room warm lamp light, sharp focus, natural skin texture, no bindi, no sindoor, single pair only, no close-up, no portrait crop, no cropped legs
```

### #1e Dual T2I full-body barefoot lean (15a-style seed) · WF `t2i` · latent **1792×2400**
<!-- created: 2026-12-10T12:27:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, maroon sleeveless blouse, cream saree with rust-gold border, bare feet, standing face to face with a 5'4" short stocky dark-skinned grey-haired man in navy shirt and charcoal jeans, bare feet, his head at her shoulder line, he leans slightly toward her, one hand near her hip, she half-lidded hesitant, full-length photograph, camera pulled back, wide shot, both figures head to feet, both feet visible at bottom, hotel room warm lamp light, sharp focus, no bindi, no sindoor, single pair only, no close-up, no cropped legs
```

### #1f Dual T2I — tent display (briefs on) · WF `t2i` or NSF · latent **1792×2400**
<!-- created: 2026-12-10T12:28:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, maroon blouse, cream saree with rust-gold border, standing close to a 5'4" short stocky shirtless middle-aged South Asian man, dark brown skin matching face and hands, grey hair, soft heavy belly, charcoal jeans open lowered, white cotton briefs on, large erect fabric tent under the briefs, skin-toned shadow under white fabric, briefs stay on, she looks down half-lidded conflicted, full-length photograph, camera pulled back, both figures head to feet, hotel room warm lamp light, sharp focus, no bindi, no sindoor, single pair only, no white shaft, no pale chest, no close-up crop
```

### #1g Dual T2I — tent caress (hand on briefs) · WF `t2i` or NSF · latent **1792×2400**
<!-- created: 2026-12-10T12:28:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, maroon blouse, cream saree with rust-gold border, standing close to a 5'4" short stocky shirtless middle-aged South Asian man, dark brown skin, grey hair, soft heavy belly, white cotton briefs on with large erect fabric tent, she caresses the tent through the briefs with one hand, half-lidded conflicted impressed eyes, briefs stay on, full-length photograph, camera pulled back, both figures head to feet, hotel room warm lamp light, sharp focus, no bindi, no sindoor, single pair only, no white shaft, no exposed penis, no pale chest, no close-up crop
```

### #1h Dual T2I — bare dark erection caress (no briefs) · WF `t2i` or NSF · latent **1792×2400**
<!-- created: 2026-12-10T12:28:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, maroon blouse, cream saree with rust-gold border, standing close to a 5'4" short stocky shirtless middle-aged South Asian man, dark brown skin matching face hands and body, grey hair, soft heavy belly, no briefs, large erect dark brown penis, she caresses the shaft with one hand, half-lidded conflicted eyes, full-length photograph, camera pulled back, both figures head to feet, hotel room warm lamp light, sharp focus, natural skin texture, no bindi, no sindoor, single pair only, not white, not pale, not chalk, no Caucasian skin, no close-up crop
```

### #1i Dual T2I — missionary she receiving · WF `t2i` or NSF · latent **1792×2400** or wider bed frame
<!-- created: 2026-12-10T12:28:00-08:00 -->

```text
m15510n4ry, rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, on her back on a hotel bed receiving missionary sex, cream saree and maroon blouse partly open, legs spread, a 5'4" short stocky middle-aged South Asian man with dark brown skin grey hair soft heavy belly between her legs penetrating her, she half-lidded conflicted yielding, both faces visible, full-length photograph, camera pulled back, warm lamp light, sharp focus, no bindi, no sindoor, single pair only, dark brown skin on him matching face, not pale, not white shaft
```

### #2a Anatomy I2I (her) · WF `i2i_single` · `image_1`=still
<!-- 2026-12-10T12:15:00-08:00 -->

```text
Edit <image1> only. Keep face, hair, pose, framing, lighting, outfit style. Change only body to bust 34D, hips 42 inches, fuller mature figure. Sharp focus, natural skin. Leave the rest unchanged.
```

### #2b Anatomy T2I full-body (her) · WF `t2i` · latent **1792×2400**
<!-- 2026-12-10T12:25:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10", bust 34D, hips 42 inches, full-length photograph, camera pulled back, wide shot, entire figure head to feet in frame, feet visible at bottom, standing, cream saree with rust-gold border, maroon blouse, soft indoor light, sharp focus, natural skin texture, no bindi, no sindoor, single subject only, no close-up, no portrait crop, no cropped legs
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

### #9a Height T2I dual full-body · WF `t2i` · latent **1792×2400**
<!-- 2026-12-10T12:25:00-08:00 -->

```text
rekha_1996, mid-50s, fair skin, dark wavy hair, 5'10" tall woman, bust 34D, hips 42 inches, standing next to a 5'4" short stocky dark-skinned man, his head at her shoulder line, full-length photograph, camera pulled back, wide shot, both entire figures head to feet in frame, both feet visible at bottom, soft indoor light, sharp focus, no bindi, no sindoor, single pair only, no close-up, no portrait crop, no cropped legs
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

### Full-body crop bans (append to positive when CFG=1)
<!-- created: 2026-12-10T12:25:00-08:00 -->

```text
no close-up, no portrait crop, no headshot, no bust shot, no waist-up, no cropped legs, feet visible at bottom of frame
```

### Neg reminder (only if CFG > 1)
<!-- 2026-12-10T12:15:00-08:00 -->
<!-- updated: 2026-12-10T12:25:00-08:00 -->

```text
blurry, blurry face, soft focus, out of focus, motion blur, smeared face, low detail face, bindi, sindoor, identity drift, pale chest, Caucasian torso, extra people, close-up, portrait crop, headshot, bust shot, waist-up, cropped legs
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
