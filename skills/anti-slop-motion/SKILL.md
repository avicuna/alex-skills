---
name: anti-slop-motion
description: "Produce non-slop AI-assisted animations, code-driven motion graphics, Blender-blocked 3D assets, and smooth scroll-scrubbed web video using verified local ffmpeg QA, dense-GOP encoding, and deterministic rendering workflows."
---

# Anti-Slop Motion & Animation Workflow

Use this skill whenever creating animations, explainer videos, interactive 3D web demos, Blender-blocked AI video, or scroll-scrubbed website heroes. The goal is production-grade motion that avoids common AI video tells (weightless float, plastic sheen, morphing text/UI, frame-rate stutter, and scroll jank).

## 1. Pick the Right Layer First

Do not reach for text-to-video diffusion when deterministic code or real 3D geometry is faster, cheaper, and cleaner:

| Deliverable | Default engine / pipeline | Why |
| --- | --- | --- |
| **Explainers, UI demos, charts, kinetic type, product walkthroughs** | **Motion Canvas** or **Remotion** or **Manim CE** (MIT, math/CS) | Frame-exact pure function `f(t)`; zero text/number hallucination; instant edits. |
| **Stylized local 3D shorts (zero cloud/SaaS)** | **`higgsfield-video-engineer`** (MIT local WebGPU path tracer) or **Blender 5.x + official local `lab/blender_mcp` (`blmcp`)** | Render frames locally and check that repeated runs match. |
| **Interactive web UI micro-animations** | **Rive** (state machines) or **Lottie** | Tiny runtime, reacts to user state, crisp vectors at any DPI. |
| **Product spins, exploded hardware/CAD, 3D exercise demos** | **Blender + Cascadeur (character physics) -> meshopt `.glb` -> Three.js / React Three Fiber** | Keep geometry fixed as the viewer orbits the model. Measure the compressed asset size. |
| **Cinematic / photoreal live-action or painterly motion** | **Blender greybox / EXR AOVs (Z-Depth, Camera Normals, MatCap+Cavity, Color-ID)** -> direct video/depth conditioning (**Seedance 2.5** `Video 1`, **Wan 2.2 VACE**, **LTX-2.x**) -> compositing & post | Locks camera choreography and staging before spending generation credits. Never turn a 3D playblast into prose if the target model accepts video/depth directly. |
| **Stylized 2D hand-drawn transitions** | **ToonComposer / AniDoc** from artist start/end keyframes + flat character sheet -> locked palette / 12 fps on-twos | Preserves linework and model consistency without skeletal stiffness. |

**Hard rule:** Never ask a video diffusion model to render on-screen text, metrics, UI chrome, logos, or diagrams. Render typography and UI deterministically in code (HTML/Motion Canvas/Remotion/After Effects) and composite them over clean plates.

## 2. Anti-Slop Craft Checklist

Enforce these before rendering or approving any clip:

1. **Lock native frame rate end-to-end:** Most video models output `24 fps`. Match timeline and export FPS (`video-prep.sh probe` checks this) so editors never introduce frame-blending cadence stutter.
2. **Ban vague quality adjectives:** Replace "cinematic" / "photorealistic" with checkable physical instructions:
   - One motivated primary light source, its direction, and what falls into shadow.
   - Surface history (dampness, wear, oxidation, matte fabric weave) to kill plastic gloss.
   - Action decomposed into **contact -> force -> reaction -> settle** inside explicit time windows. Keep intricate finger-object contact and liquid pours off-screen or split across a cut.
3. **Flatten character/product reference sheets on 18% neutral grey:** Multi-panel turnaround sheets (front, back, tight face) must use shadowless flat lighting on uniform 18% grey so baked studio shadows never fight scene lighting.
4. **Farm cheap seeds before 1080p:** Iterate camera and staging at `480p` (or low-res local turbo), lock one winning seed, refine, then upscale.
5. **Post-production & audio discipline:** Never apply global sharpening (amplifies diffusion noise). Match blacks, add subtle temporally stable film grain and light halation last (verify on a phone screen), cut tightly (2–4s motivated beats), and normalize audio to **`-16 LUFS` / `-1.5 dBTP`** with ducked music beds.

## 3. Code-Driven Determinism & Visual QA Gates

Before exporting any final code-driven animation (Motion Canvas, Remotion, Three.js, Blender):

1. **Pure-time invariants (G1–G3):** Drive every transform from `t` or `frame` (never CSS transitions, `@keyframes`, `setTimeout`, or unseeded `Math.random()`). Rendering the same frame twice, seeking in reverse/shuffled order, or cold-seeking straight to frame `N` must produce identical pixels.
2. **Always inspect rendered evidence:** Generate a timestamped contact sheet with `scripts/video-prep.sh contact-sheet` and visually inspect the image before shipping. When viewport previews and numeric audits disagree, trust the rendered output.

## 4. Scroll-Scrubbed Web Video Rules

Long gaps between keyframes can cause stutter during scroll. Measure the source clip with `scripts/video-prep.sh probe`.

- **Re-encode with dense GOPs:** Run `scripts/video-prep.sh scrub-desktop` (`-g 8`, CRF 20, `-sc_threshold 0`, `-movflags +faststart`, audio stripped) and `scripts/video-prep.sh scrub-mobile` (`<=720p`, `-g 4`, CRF 23).
- **Extract exact post-encode posters:** Run `scripts/video-prep.sh poster` on the *encoded* clip (never use a separate concept still). Make the preloaded poster the LCP element (ensure the `<video>` box is never taller than its poster due to viewport rounding).
- **Runtime invariants:** Coalesce seeks while `video.seeking === true`, fetch same-origin clips to `Blob` URLs (ensure `media-src blob:` in CSP) or use WebCodecs + WebGL2 (`scrollfilm`), keep `<=32 MiB` desktop / `<=16 MiB` mobile budgets, and skip all video fetches under `prefers-reduced-motion` (static poster + semantic HTML chapters).

## 5. Bundled Deterministic Helper (`scripts/video-prep.sh`)

Run from this skill's root directory (requires `ffmpeg` and `ffprobe`):

```bash
# Inspect fps, codec, resolution, keyframe count, and max keyframe gap
scripts/video-prep.sh probe input.mp4

# Generate a timestamped visual QA contact sheet for Claude/Codex inspection
scripts/video-prep.sh contact-sheet input.mp4 qa-sheet.png [fps=1] [cols=4]

# Extract exact first and exact final frame (uses -vf reverse for last frame)
scripts/video-prep.sh bounds input.mp4 /tmp/clip-bounds

# Encode dense-GOP scroll-scrubbing desktop & mobile MP4s + exact first-frame poster
scripts/video-prep.sh scrub-desktop input.mp4 public/hero.mp4
scripts/video-prep.sh scrub-mobile input.mp4 public/hero-mobile.mp4
scripts/video-prep.sh poster public/hero.mp4 public/hero-poster.png

# Mux audio normalized to -16 LUFS / -1.5 dBTP
scripts/video-prep.sh loudnorm video.mp4 audio.wav final.mp4
```

## 6. Security & Compliance Guardrails

- **Local Blender MCP only:** Use official `lab/blender_mcp` (`blender-mcp` over stdio), never cloud-relayed WebSocket bridges that expose arbitrary local Python execution (`exec()`) to third-party servers. Keep the Blender MCP add-on disabled when not actively running a session.
- **Enterprise boundaries:** Never upload proprietary assets, unreleased hardware, or PII to consumer AI video SaaS that trains on inputs by default or lacks verified residency/IP indemnity. Use local code-driven engines (Motion Canvas, Manim CE, Blender, `higgsfield-video-engineer`) or formally approved enterprise-indemnified tools.
