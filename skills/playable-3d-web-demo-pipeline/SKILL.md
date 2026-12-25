---
name: "Playable 3D Web Demo Pipeline"
description: "End-to-end pipeline for building AAA-looking, engine-free 3D browser games and demos (Cycles look-lock, Blender/meshopt assets, Three.js WebGPU/WebGL2 or raw WebGPU, Rapier physics, multi-touch mobile controls, visual-diff QA)."
---
# Playable 3D Web Demo Pipeline

Use this end-to-end blueprint to build AAA-looking, playable 3D browser games and interactive web demos without a traditional game engine (Unity/Unreal/Godot), targeting smooth performance on both desktop and mobile.

For deep technical recipes on lighting, shaders, and asset compression, pair with `browser-3d-lookdev-and-rendering`. For visual parity scoring, robot playtesting, and performance passes, pair with `browser-3d-verify-and-optimize`.

## Phase 1: Lock the Look Offline First
Do not start by writing browser rendering code blind. Establish a concrete visual target first:
1. **Inspect the benchmark:** Read linked repos, shaders, audio notes, and live demos to identify the real rendering and physics techniques.
2. **Create a ground-truth visual target (pick the strongest fit):**
   - **Blender Cycles film/stills (highest craft):** Build the core hero/environment in headless Blender Cycles first and render a short reference sequence or multi-angle hero/interior/scenery stills. This locks geometry, proportions, and lighting before any real-time compromises.
   - **Reference sheets & motion clips:** Generate cohesive lighting/material reference sheets (environment palette, hero turnaround, surface cues) and short video clips for complex motion or material destruction (shattering, cloth, foliage sway).

## Phase 2: Procedural + Scan Asset Pipeline
Avoid hand-coding crude geometric primitives in the browser:
1. Create a reproducible `pipeline/` folder of headless Blender 5.x Python scripts (`blender --background --python ...`) for the hero subject (with real geometry, UV-mapped decals, articulated parts, and cockpit/interior if first-person) and modular scenery.
2. Combine procedural Blender geometry with CC0 PBR scans (Poly Haven, ambientCG), real-world geo data (OpenStreetMap / Overture Maps for cities), or AI 3D meshes where appropriate.
3. Generate **3–5 LOD tiers** for dense foliage/props plus **billboard impostors** for distant scenery.
4. Compress meshes with `meshoptimizer` (`gltfpack` / meshopt quantization) and textures with KTX2 or WebP, exporting into `public/assets/` alongside a `MANIFEST.json`.
5. Render and visually inspect headless verification stills before moving to the browser engine.

## Phase 3: Engine-Free Browser Renderer & Physics
Choose the lightest rendering layer that meets the visual target:
- **Default (desktop + mobile):** TypeScript + Vite + **Three.js** using `WebGPURenderer` with automatic `WebGL2` fallback (or pure `WebGL2` when strict mobile Safari stability is top priority).
- **Desktop-first Cycles-parity benchmark:** Custom **TypeScript + WGSL WebGPU** renderer with `meshoptimizer` as the sole geometry dependency when zero framework overhead is required.

Implement core systems cleanly:
1. **Real-time path-traced look:** Follow an explicit graphics spec—never prompt "make it AAA." Include HDRI IBL, PBR normal/roughness maps, soft and contact shadows, baked Cycles sky/bounce light volumes or directional probes, atmospheric depth/fog, ACES Filmic tone mapping, bloom, subtle halation/grain, and two-layer rendering (crisp cockpit/foreground over motion-blurred world) for first-person views.
2. **Fixed-timestep physics:** Use **Rapier 3D (WASM)** at 60 Hz for rigid bodies/destruction, or a custom high-frequency fixed-timestep loop (240–480 Hz) for vehicles/flight, plus compact C/Rust-to-WASM kernels for specialty sim (cloth, fracture).
3. **Procedural Web Audio:** Synthesize responsive audio with `AudioWorklet` (with a clean fallback) so the bundle stays lean, and unlock `AudioContext` cleanly on the first user gesture.
4. **Cameras & attract mode:** Provide multiple camera views (chase, cockpit/interior, hood/orbit) and a `?auto=1` AI/autopilot mode for instant demos and automated visual checks.

## Phase 4: Desktop Keyboard & Mobile Multi-Touch Controls
1. Keep desktop keyboard controls responsive and the HUD uncluttered.
2. Automatically show touch controls on coarse-pointer devices (`(pointer: coarse)` / `maxTouchPoints > 0`):
   - **Left thumb zone:** Proportional analog joystick (`-1.0` to `+1.0`, ~8% center deadzone, clamped at ring edge, smooth spring-back on release) or directional pad with generous hit targets.
   - **Right thumb zone:** Throttle/primary action and brake/secondary buttons (plus boost/drift/jump as needed).
   - **Tappable HUD:** Camera switch, mute/unmute, and restart positioned clear of timers, gauges, or pace notes in both landscape and portrait.
3. Implement multi-touch with `PointerEvent` (`pointerId` tracking, `setPointerCapture`, and full input reset on `pointerup`, `pointercancel`, `lostpointercapture`, `blur`, and `visibilitychange`) so players can steer and act simultaneously without stuck inputs.
4. Configure mobile browsers properly: `viewport-fit=cover`, `env(safe-area-inset-*)`, `touch-action: none`, `user-select: none`, and `AudioContext.resume()` on the first tap.

## Phase 5: Automated Critique, Robot Playtest & Optimization Pass
Never ship the first working build:
1. Run an automated visual self-critique loop comparing live headless-browser frames against the Phase 1 reference stills/film (numeric SSIM/pixel-diff script plus visual inspection) until flat web-demo artifacts disappear.
2. Run a headless Chromium **robot playtester** across desktop and mobile (landscape + portrait with touch emulation) to catch stuck spots, collision clips, mirrored decals, HUD collisions, and console errors.
3. Run a **dedicated performance pass** (separate focused pass or agent) to enforce draw-call/triangle budgets, GPU frustum culling, instancing, LOD transitions, Web Worker decoding, and fast initial load time.

## Phase 6: Ship Cleanly
1. Verify `npm run build` passes with zero TypeScript or bundler errors.
2. Commit to a feature branch and open a draft pull request rather than pushing directly to `main`.
3. Deploy static builds to a live preview URL and verify HTTP 200 on the page, JS/WASM bundles, and every `.glb`/texture asset.
4. Report the live URL, key screenshots, local run instructions, and plain disclosure of anything not yet verified on real hardware or by ear.
