---
name: "Browser 3D Lookdev and Rendering"
description: "Achieve AAA browser 3D visuals without a game engine: Cycles look-locking, baked light probes, layered cockpit rendering, explicit PBR/ACES/shader checklists, and meshoptimizer/LOD asset packing."
---
# Browser 3D Lookdev and Rendering

Use this skill when designing or upgrading the visual pipeline of a browser 3D game or interactive demo so it achieves AAA/film-grade visuals without Unity, Unreal, or Godot.

## 1. Choose the Right Browser Rendering Layer
- **Three.js `WebGPURenderer` (with `WebGL2` fallback):** Best default for high-craft cross-platform browser 3D (supports TSL/WGSL node shaders, compute culling, and broad fallback).
- **Three.js `WebGL2`:** Best when guaranteed iOS Safari and older mobile compatibility is the top constraint.
- **Custom TypeScript + WGSL WebGPU (no Three.js):** Use when building a desktop-first showcase that needs tight control over render passes, GPU culling, custom baked light volumes, and minimal bundle overhead (`meshoptimizer` as sole geometry dependency).

## 2. Offline Look-Locking Before Real-Time Code
Never ask an agent to "make it look AAA" in the abstract. Lock the visual ground truth first:
1. **Blender Cycles target:** Render headless Cycles stills or a short reference sequence from the exact camera angles the game will use. Reuse the same Blender scene geometry for real-time exports.
2. **Material & motion studies:** For complex effects (glass shattering, wood splintering, wet asphalt, cloth), collect or generate short reference clips and inspect frame-by-frame behavior before writing shaders or physics.
3. **Explicit rendering checklist:** Specify exact lookdev primitives in every implementation prompt:
   - Physically based materials (albedo, normal, roughness, metalness, ambient occlusion maps; CC0 scans from Poly Haven / ambientCG where appropriate).
   - HDRI image-based lighting (IBL) plus a key directional sun/moon with soft shadows and contact shadows.
   - Atmospheric perspective (height/distance fog, aerial scattering, volumetric god-rays or dust motes).
   - Filmic post-processing: **ACES Filmic tone mapping**, calibrated exposure, subtle bloom/halation on specular highlights, anti-aliasing (TAA/MSAA/FXAA), optional subtle motion blur, and light film grain.

## 3. Fake Path-Tracing in Real Time
The leap from "web demo" to "AAA" comes from light transport tricks, not raw polygon count:
1. **Bake Cycles sky & bounce light:** Bake indirect lighting and sky occlusion in Blender Cycles into lightmaps, 3D light volumes, or directional irradiance probes (e.g., 24-direction probes along a track or corridor so canopy/window light dynamically modulates across moving vehicles or interiors).
2. **Two-layer cockpit / foreground rendering:** For first-person or cockpit views, render the world pass with world-space motion blur and depth, then composite the cockpit/hands/HUD geometry in a crisp foreground pass so interiors stay razor-sharp without ghosting.
3. **Surface realism shaders:** Write targeted custom GLSL/WGSL/TSL shaders for high-impact surfaces—wet roads with roughness-masked puddles and planar/SSR reflections, triplanar terrain blending, wind-animated foliage vertex displacement, and Fresnel rim lighting.

## 4. Asset Optimization & Streaming
1. **Mesh compression:** Run `meshoptimizer` (`gltfpack -cc` / quantization + meshlet optimization) on every `.glb` export; pair with `fflate` for fast binary decompression when streaming custom formats.
2. **Foliage & dense scenery:** Author **3–5 LOD levels** per hero plant/tree, swap distant clutter to **octahedral or cross-card billboard impostors**, and render via GPU instancing + frustum/distance culling.
3. **Texture discipline:** Use power-of-two KTX2 (BasisU) or compressed WebP textures, pack ORM (Occlusion/Roughness/Metalness) into a single RGB channel texture, and enforce a strict VRAM budget so mobile Safari never jetsam-kills the tab.
4. **Lighting & exposure sanity check:** Audit every material under both bright sky and dark/torch/headlight conditions to ensure zero blown-out highlights, crushed blacks, or plastic specular sheen.
