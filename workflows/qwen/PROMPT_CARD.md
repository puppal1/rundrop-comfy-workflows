# Qwen image recipe (Rekha) — T2I · Edit · Inpaint · ID restore
<!-- created: 2026-12-10T00:42:00-08:00 -->
<!-- updated: 2026-12-10T10:03:00-08:00 — HOLD Edit 2511; active = Heretic TE + Image 2.1 -->

Qwen is **not Flux**. Text tower is VL/LLM-literal. One intensifier max. No tag soup.

**Active plan (2026-12-10):** **Heretic TE + Qwen-Image 2.1** (T2I / NSF). **HOLD Edit 2511** — dual-ref / Edit sections below stay for later, do not prioritize. <!-- 2026-12-10T10:03:00-08:00 -->

### Guide sources (read these)
<!-- created: 2026-12-10T09:32:00-08:00 -->

| Guide | URL |
|---|---|
| PixelDojo prompting tips | https://pixeldojo.ai/guides/qwen-image-2-1-prompting-guide |
| stablediffusion.fr prompts + settings | https://stablediffusion.fr/guide/qwen-image-2-1 |

**From PixelDojo (aligned with our Edit/dual-ref):** quote on-image text · name type/style · draft Turbo → finish full · number each ref + give it a job · say what to keep on edits · rare trigger · lower LoRA strength when stacking · match AR to job (2:3/3:4 portrait, 16:9 banner, 9:16 story, 1:1 tile). Weak vs strong: concrete camera/light/detail beats `8k/masterpiece`; edit = change + keep list; multi-ref = `image 1` / `image 2` with roles.

**From stablediffusion.fr:** sentences not tags; order = medium+subject → setting → light **with direction** → framing → materials/palette → restrictions **in the positive** (CFG 1 ignores neg). Quote + place text or say `no lettering`. CFG 1 = flat/fast (official template); their quality preset CFG **3** + neg + APG/FreSca · euler/simple · 20–25 steps — composition ≈ same as CFG1, materials sharper. Turbo = draft/photo-leaning; base for painted/crafted medium. Seed ≠ portable across resolution.

**Ours (not in those guides):** numeric body dims (`bust 34D`, `hips 42 inches`) beat subjective size — keep using.

### Numeric dimensions (preferred over subjective size)
<!-- created: 2026-12-10T09:24:00-08:00 -->

Qwen follows **measured** body specs better than vibe words (`large`, `very full`, `heavy`). Prefer inches / cup / dress numbers; keep one clear height word or try numeric height next.

| Prefer | Avoid / weaker |
|---|---|
| `bust 34D`, `hips 42 inches`, `waist 28 inches` | `large natural breasts`, `very wide hips`, `very full heavy buttocks` |
| `5'10"` or `178 cm` (untested here — try next) | stacked `tall` / `towering` / `very very tall` |
| one number set per subject | mixing numbers + `very very` essays |

**Example anchor:** `rekha_1996, mid-50s, bust 34D, hips 42 inches, …` then outfit / framing. <!-- 2026-12-10T09:24:00-08:00 -->  
Duals: give **her** numbers first; man = short clause (`short below-average height`, or later `5'4"`) — don’t stack subjective bulk on him.

| Model | Job | Prompt type |
|---|---|---|
| **Qwen-Image 2.1** + rekha LoRA + **Heretic TE** | T2I / NSF seeds — **ACTIVE** | Short caption · trigger first |
| **Qwen Edit 2511** | Mid-vid still edits | **HOLD** — imperative + keep list (parked) <!-- 2026-12-10T10:03:00-08:00 --> |
| **Edit 2511 + mask** | Surgical inpaint | **HOLD** |
| **Flux Dev masked** | Height / hip silhouette grow | Keep using `EDIT_ROUTES.md` until Edit returns |

**Do not** train char LoRA on Edit. **Do not** load 2512 weights on 2.1. <!-- 2026-12-10T09:21:00-08:00 -->

---

## T2I — Qwen-Image 2.1 (+ rekha)
<!-- created: 2026-12-10T00:42:00-08:00 -->

### Order
<!-- 2026-12-10T00:42:00-08:00 -->

1. `rekha_1996`
2. age / face (one short clause)
3. framing — `waist-up` | `full-body head-to-toe`
4. outfit (concrete colors)
5. other person (short tail, duals only)
6. light + camera
7. `no bindi, no sindoor` · anti-blur tail when needed

### Templates
<!-- 2026-12-10T00:42:00-08:00 -->

**ID gate (must pass before duals):**
```
rekha_1996, mid-50s Indian woman, fair skin, dark wavy shoulder hair, waist-up portrait, soft window light, 85mm, no bindi, no sindoor
```

**Solo full-body:**
```
rekha_1996, mid-50s Indian woman, fair skin, dark wavy hair, full-body head-to-toe, cream saree with gold border, standing on marble floor, soft daylight, 50mm, no bindi, no sindoor
```

**Dual (Rekha first):**
```
rekha_1996, mid-50s Indian woman, fair skin, dark wavy hair, bust 34D, hips 42 inches, waist-up, cream blouse, next to short below-average height man in grey shirt, soft indoor light, 50mm, no bindi, no sindoor
```

**Solo / dual with dims + tall (current practice):**
```
rekha_1996, mid-50s, fair skin, dark wavy hair, tall 5'10", bust 34D, hips 42 inches, full-body head-to-toe, cream saree with rust-gold border, soft indoor light, no bindi, no sindoor
```

### Anti-blur (every pos / neg when sharpness matters)
<!-- created: 2026-12-10T09:21:00-08:00 -->

**Pos tail:** `sharp focus, crisp facial detail, clear skin texture, no motion blur, steady facial features`  
**Neg add:** `blurry, blurry face, soft focus, out of focus, motion blur, smeared face, low detail face`

### Never (T2I)
<!-- 2026-12-10T00:42:00-08:00 -->

- `very` / `very very` / `extremely` stacks
- stacked height words (`towering` + height)
- man described before Rekha
- Flux purple prose / mood essays
- re-essay LoRA face/hair when trigger is loaded
- contradictory body (`fat` + `athletic`)

### Infer knobs
<!-- 2026-12-10T00:42:00-08:00 -->
<!-- updated: 2026-12-10T09:32:00-08:00 — fr guide CFG3 note -->

| Path | Settings |
|---|---|
| Dual / ID keeper (our default) | euler · simple · cfg **1** · 16–20 · **no** Turbo · strength_clip **0** · put exclusions in **positive** |
| Draft | + Turbo 8-step · 768² OK |
| Quality materials (fr guide) | cfg **3** + neg + APG/FreSca · euler/simple · 20–25 · slower; try if CFG1 looks flat |

Pick **size before seed** — same seed at different MP ≠ same picture (fr guide).

---

## Edit 2511 — instruction edits (no mask / whole frame)
<!-- created: 2026-12-10T09:21:00-08:00 -->

Write a **command**, not a caption. One edit per run. Always name what **stays**.

```
Replace his navy shirt with bare dark-brown chest matching his face and hands; keep her face, hair, saree, pose, and the room unchanged.
```

Rules: <!-- 2026-12-10T09:21:00-08:00 -->
- Imperative: `Replace` / `Remove` / `Change only…`
- Keep list: face, hair, skin, outfit, pose, background
- Multi-ref: `Picture 1`, `Picture 2` in attach order
- Expression/makeup changes must stay subtle
- Always edit from the **original** still when possible — chained edits drift
- Lightning path: often **4 steps · CFG 1**

---

## Inpaint — Edit 2511 + mask
<!-- created: 2026-12-10T09:21:00-08:00 -->

1. Mask slightly **larger** than the fix; grow + feather.  
2. Prompt: **scene → masked change → leave rest**

```
The tall woman in a cream saree stands beside a short dark-skinned man in a navy shirt. In the masked area only, remove his shirt so his dark brown soft belly matches his face. Leave the rest of the image unchanged.
```

- **Reference Latent ON** = subtle consistency  
- **OFF** = bigger replace (if “no change,” turn OFF)  
- Crop ≈1024² patch + stitch when available  

---

## Dual-ref ID restore (blurry / last-frame ID loss) — KEEP IN USE
<!-- created: 2026-12-10T09:21:00-08:00 -->

**Use case:** Wan (or any) motion drifts — last frame blurry / wrong faces. Restore both IDs from the motion **start seed** while keeping current pose/progress.

| Input | Role |
|---|---|
| **Picture 1** | Base seed that started the first motion (sharp IDs — her + him) |
| **Picture 2** | Current progress last frame (pose / wardrobe; blurry or ID loss) |

**Prompt:**
```
Picture 1 is the identity reference for both people. Picture 2 is the current scene to keep.
Rebuild Picture 2 so both faces and skin tones match Picture 1 exactly — same woman identity, same man identity, dark brown skin on the man matching his face and hands.
Keep Picture 2 pose, body positions, framing, outfits, and room lighting unchanged.
Remove blur and restore crisp facial detail and clear skin texture. Leave everything else the same.
```

**Shorter:**
```
Using Picture 1 for both identities, restore the faces in Picture 2 to match Picture 1. Keep Picture 2 pose, clothes, and composition. Sharp focus, no blur, no identity drift.
```

Rules: <!-- 2026-12-10T09:21:00-08:00 -->
- Order fixed: **seed = Pic 1**, **last frame = Pic 2**
- One job only: ID + deblur — don’t also change clothes/act
- Faces-only mush → mask both faces (+ soft hairline)
- Whole frame soft → full edit, no mask
- Don’t chain restore→restore; if soft again, Pic 1 = **original seed** again
- Reference Latent **on** for subtle face restore · Lightning 4 / CFG 1 OK

---

## Man skin / shirt-off bias
<!-- created: 2026-12-10T09:21:00-08:00 -->

Bare torso often bleaches to pale/Caucasian. Do **not** ethnicity-swap to “fix” darkness.

**Lock:** `same dark brown skin on his bare chest matching his face and hands, deep tan South Asian complexion, not pale, not Caucasian`  
**Neg:** `pale chest, fair skin man, white torso, Caucasian, European skin`  
Prefer **Edit/inpaint shirt-off still** then Wan hold, if Wan keeps bleaching.
