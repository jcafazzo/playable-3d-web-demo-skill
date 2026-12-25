---
name: "Playable 3D Web Demo Pipeline"
description: "End-to-end pipeline for building AAA-looking, engine-free 3D browser games and interactive web demos with Cycles reference parity, articulated IK rigs, baked probes, and crash-free desktop/mobile QA."
---
# Playable 3D Web Demo Pipeline

Use this end-to-end blueprint to build AAA-looking, playable 3D browser games and interactive web demos without a traditional game engine (Unity/Unreal/Godot), targeting smooth, crash-free performance on desktop, iPad, and mobile.

For deep technical recipes on lighting, shaders, and asset compression, pair with `browser-3d-lookdev-and-rendering`. For visual parity scoring, robot playtesting, and performance passes, pair with `browser-3d-verify-and-optimize`.

## Phase 1: Lock the Look Offline First
Do not start by writing browser rendering code blind. Establish a concrete ground-truth visual target first:
1. **Inspect the benchmark:** Read linked repos, technical writeups, shaders, audio notes, and live demos to identify the real rendering, rigging, and physics techniques.
2. **Create camera-matched Cycles target frames (highest craft):** Build the core hero, interior, and environment in headless Blender 5.x Cycles first and render reference stills (chase/establishing, first-person cockpit/interior, close-up/hood) using the exact camera matrices, poses, terrain geometry, and nearby prop transforms the browser engine will use.
3. **Supplement with reference sheets and motion clips:** Generate cohesive lighting/material reference sheets (environment palette, hero turnaround, surface cues) and short video clips for complex motion or material behavior before writing real-time shaders.

## Phase 2: Procedural, Articulated + Scan Asset Pipeline
Avoid hand-coding crude geometric primitives or static mannequins in the browser:
1. Create a reproducible `pipeline/` folder of headless Blender 5.x Python scripts (`blender --background --python ...`) for the hero subject (with real geometry, UV-mapped decals, articulated moving parts, and cockpit/interior if first-person) and modular scenery.
2. **Rig first-person hands, limbs, and controls properly:** Never leave static hands glued near a moving wheel or control. Export articulated upper arms, forearms, gloved hands with overlapping cuffs, pivoted head/helmet, and moving controls (steering wheel, gear lever, throttle) so the runtime can animate them cleanly without gaps or clipping.
3. **Bake lightweight Cycles lighting data:** For interiors and cockpits, bake directional Cycles irradiance probes (for example, 36 directional samples across key cabin points, under 1 KB) so canopy shadows and sky light can sweep dynamically across sleeves, gloves, controls, and dash at runtime.
4. Combine procedural Blender geometry with CC0 PBR scans (Poly Haven, ambientCG), real-world geo data (OpenStreetMap / Overture Maps), or AI 3D meshes where appropriate. Generate **3-5 LOD tiers** for dense foliage/props plus **billboard impostors** for distant scenery.
5. Compress meshes with `meshoptimizer` (`gltfpack` / meshopt quantization) and textures with KTX2 or WebP, exporting into `public/assets/` alongside a `MANIFEST.json`. Render and visually inspect headless verification stills before moving to the browser engine.

## Phase 3: Engine-Free Browser Renderer, IK & Audio
Choose the lightest rendering layer that meets the visual target:
- **Default (desktop + mobile):** TypeScript + Vite + **Three.js** using `WebGPURenderer` with automatic `WebGL2` fallback (or pure `WebGL2` when strict iOS/iPadOS Safari and WebKit stability is top priority).
- **Desktop-first Cycles-parity benchmark:** Custom **TypeScript + WGSL WebGPU** renderer with `meshoptimizer` as the sole geometry dependency when zero framework overhead is required.

Implement core systems cleanly:
1. **Pre-boot device budget (`src/device.ts`):** Pick the GPU and audio allocation tier *before* booting the renderer so 4 GB mobile/iPad WebKit devices never allocate full desktop HDR targets. On touch/iOS/coarse-pointer devices, use a compact tier (single-sample RGBA8, no bloom, 1024 shadow maps, capped textures, ~50-65 MiB peak tracked GL memory, and WebGL context-loss recovery).
2. **Real-time path-traced look:** Follow an explicit graphics spec, never a vague "make it AAA" prompt. Include HDRI IBL, PBR normal/roughness maps, soft and contact shadows, runtime-modulated baked Cycles directional probes, atmospheric depth/fog, ACES Filmic tone mapping, and crisp foreground rendering (masking the cockpit/near-field out of world speed motion blur without allocating extra render targets).
3. **Zero-allocation runtime IK and secondary motion:** Drive articulated limbs with an analytical 2-bone IK solver (with outward elbow poles) tracking steering/control travel, timed interaction sequences (such as lifting a hand off the wheel to grab and throw a gear lever on shifts), and subtle head/helmet cornering lean and bump response.
4. **Fixed-timestep physics:** Use **Rapier 3D (WASM)** at 60 Hz for rigid bodies/destruction, or a custom high-frequency fixed-timestep loop (240-480 Hz) for vehicles/flight, keeping physics deterministic across frame rates and device tiers.
5. **Hybrid procedural + stem Web Audio:** Combine `AudioWorklet` DSP synthesis with generated 48 kHz stereo stems audited by ear when rich sound design matters. Decode audio clips sequentially (one at a time, never in a parallel burst), cap active voices per tier, provide shorter mono loops for the compact tier, release voices cleanly on mute/restart/background, and unlock `AudioContext` synchronously on the first user gesture.
6. **Cameras & attract mode:** Provide multiple camera views (chase, cockpit/interior, hood/orbit) and a `?auto=1` AI/autopilot mode for instant demos and automated visual checks.

## Phase 4: Desktop Keyboard & Mobile Multi-Touch Controls
1. Keep desktop keyboard controls responsive and the HUD uncluttered.
2. Automatically show touch controls on coarse-pointer devices (`(pointer: coarse)` / `maxTouchPoints > 0`):
   - **Left thumb zone:** Proportional analog joystick (`-1.0` to `+1.0`, ~8% center deadzone, clamped at ring edge, smooth spring-back on release) or directional pad with generous hit targets.
   - **Right thumb zone:** Throttle/primary action and brake/secondary buttons (plus boost/drift/jump as needed).
   - **Tappable HUD:** Camera switch, mute/unmute, and restart positioned clear of timers, gauges, or pace notes in both landscape and portrait.
3. Implement multi-touch with `PointerEvent` (`pointerId` tracking, `setPointerCapture`, and full input reset on `pointerup`, `pointercancel`, `lostpointercapture`, `blur`, and `visibilitychange`) so players can steer and act simultaneously without stuck inputs.
4. Configure mobile browsers properly: `viewport-fit=cover`, `env(safe-area-inset-*)`, `touch-action: none`, `user-select: none`, and `AudioContext.resume()` on the first tap.

## Phase 5: Automated Cycles Parity, Rig Checks & Multi-Engine QA
Never ship the first working build:
1. **Cycles-to-live visual parity loop (`compare.py`):** Capture live browser frames from the exact same camera poses as the Phase 1 Cycles reference renders and score them numerically (SSIM/structural match, Lab color/luminance balance) plus visual inspection. Run multiple focused refinement passes (lighting, wet/rough specular response, shadow depth, dark trim, exposure, probe modulation) until scores and side-by-side frames make an unmistakable leap toward the Cycles targets.
2. **Rig and clearance verification:** Run automated joint-limit sweeps (`check-driver.mjs`) and Blender mesh-clearance checks (`check_clearance.py`) across steering lock and interaction poses to catch detached wrists, sleeve gaps, or dash clipping.
3. **Multi-engine browser QA & memory leak gate:** Run a headless **Chromium and WebKit** QA suite across desktop, iPad (landscape + portrait), and iPhone profiles with touch emulation:
   - Confirm zero console, page, or WebGL errors and bit-exact physics parity.
   - Enforce peak tracked GL memory, audio PCM, and draw-call budgets (keeping mobile/iPad compact tier under ~65-70 MiB peak GL memory).
   - Serialize GLB and image decoding, batch static geometry, and verify zero geometry or texture growth across 3+ finish-and-restart cycles.

## Phase 6: Ship Cleanly
1. Verify `npx tsc --noEmit`, `npm run build`, and audio/rig/browser QA scripts all pass cleanly.
2. Commit to a feature branch and open a draft pull request rather than pushing directly to `main`.
3. Deploy static builds to a live preview URL and verify HTTP 200 on the page, JS/CSS/WASM bundles, and every `.glb`, texture, and audio asset.
4. Report the live URL, side-by-side comparison screenshots (Cycles target vs live views), performance/QA numbers, local run instructions, and plain disclosure of anything not yet verified on physical hardware or by ear.
