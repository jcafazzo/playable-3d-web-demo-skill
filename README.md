# Browser 3D Gaming & Demo Skills Suite

A consolidated suite of three portable Agent Skills (`SKILL.md`) for building AAA-looking, engine-free 3D browser games and interactive demos across **Grok Bot**, **Claude Code**, **Codex**, **Cursor**, and **Antigravity**.

## Included Skills

1. **`playable-3d-web-demo-pipeline`** (also mirrored at root `SKILL.md`): End-to-end 6-phase blueprint — offline Blender Cycles / video look-locking, headless Blender 5.x + CC0 + `meshoptimizer` asset pipeline, Three.js (`WebGPURenderer` / `WebGL2`) or custom TypeScript + WGSL WebGPU renderer, fixed-timestep physics (Rapier WASM / 240–480 Hz) + Web Audio, desktop + multi-touch mobile `PointerEvent` analog controls, and verified shipping.
2. **`browser-3d-lookdev-and-rendering`**: Technical rendering & lookdev recipe — Cycles reference stills/films, baked sky/bounce directional light probes, two-layer cockpit/world rendering, explicit PBR/HDRI/ACES/post-FX checklists, `meshoptimizer` + 3–5 LODs + billboard impostors.
3. **`browser-3d-verify-and-optimize`**: QA, visual self-critique, and optimization pass — numeric frame-diff scoring (`compare.py`/SSIM) against offline targets, persistence polish loops, headless Chromium robot playtesting (desktop + mobile touch), and dedicated performance passes (draw calls, GPU culling, instancing, Web Workers).

## Install for Claude Code, Codex, and Cursor

```bash
./install.sh
```

Or install into a specific project or harness directory:

```bash
./install.sh /path/to/repo/.claude/skills /path/to/repo/.cursor/skills
```

## License

MIT
