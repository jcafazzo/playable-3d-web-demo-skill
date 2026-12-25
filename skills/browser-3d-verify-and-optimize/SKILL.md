---
name: "Browser 3D Verify and Optimize"
description: "Visual self-critique, robot playtesting, and dedicated performance optimization pass for browser 3D games and demos (frame-diff scoring, multi-touch QA, draw-call/LOD/worker perf pass)."
---
# Browser 3D Verify and Optimize

Use this skill after an initial playable 3D browser build exists to drive it from "working web demo" to verified, high-FPS, visually polished software.

## 1. Automated Visual Self-Critique Loop (Persistence Pass)
Never stop after the first build that compiles and renders:
1. **Numeric parity scoring (`compare.py`):** When an offline Blender Cycles render or reference frame exists, capture the matching live camera angle in headless Chromium and score it against the reference (SSIM, LPIPS/perceptual diff, luminance/histogram delta, and sky/ground exposure ratios).
2. **Iterative polish loop:** Inspect side-by-side screenshots, list every concrete defect (flat shading, plastic specular, floating props, mirrored UV decals, clipped HUD, harsh shadow seams, muddy distance fog), fix the highest-impact defects, and re-capture until scores plateau and visual defects are gone.

## 2. Headless Robot Playtester
Automate gameplay and interaction checks in headless Chromium (Playwright/Puppeteer) across at least three viewports—desktop (`1280×720`), mobile landscape (`844×390`, touch enabled), and mobile portrait (`390×844`, touch enabled):
1. **Boot & asset integrity:** Assert zero uncaught page errors, zero WebGL/WebGPU shader compile errors, zero console errors, and HTTP 200 for the HTML shell, JS/WASM bundles, and every `.glb`/texture asset.
2. **Autopilot / robot exploration:** Drive or move through the scene (`?auto=1` or scripted input sequences) to detect collision stuck spots, falling through terrain, camera clipping through walls, and broken respawn/restart flows.
3. **Touch & audio checks:** Verify start-overlay dismissal via both keyboard and touch tap, simultaneous multi-touch steering + action (`PointerEvent` with multiple active `pointerId`s), clean input release on `pointercancel`/`blur`, camera switching, and `AudioContext` unlock on first gesture.

## 3. Dedicated Performance Optimization Pass
Run a focused pass—or a separate optimization agent—whose sole mandate is "make it faster without losing visual fidelity":
1. **Measure first:** Record cold load time, time-to-first-frame, FPS/frame-time percentiles, draw calls, visible triangles, JS heap growth over 60 seconds, and total transfer size.
2. **Cut draw calls & geometry cost:**
   - Merge static geometry by material and instance repeated props/foliage.
   - Verify LOD switching distances and billboard impostor handoffs.
   - Add frustum and distance culling (CPU bounding-sphere or GPU compute culling on WebGPU).
3. **Eliminate main-thread stalls:**
   - Move mesh decompression (`meshoptimizer`/`fflate`), procedural terrain/geo parsing, and heavy physics prep into **Web Workers**.
   - Pre-compile shaders and warm up pipelines before dismissing the loading overlay so the first 3 seconds of gameplay never hitch.
   - Avoid per-frame allocations (`new THREE.Vector3()`, array spreads, GC churn) inside the render/physics tick.
4. **Re-measure and report exact deltas:** Report before/after numbers (load time, draw calls, triangles, heap growth, FPS) and explicitly disclose what was verified in headless Chromium versus what still needs a real laptop GPU or real phone thumb/ear check.
