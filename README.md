# TorchLit 2D Lite — 6 Free MIT Godot 4 Shaders + 18 Presets

Ready-to-drop `canvas_item` pixel shaders and `.tres` `ShaderMaterial` presets for **Godot 4.2, 4.3, and 4.4** (Compatibility, Mobile, and Forward+).

> **Godot 4.3+ Compatibility Note (`v_modulate` Verified):** All 6 shaders forward vertex `COLOR` via `varying vec4 v_modulate;` (rather than reading `COLOR` inside `fragment()`) to prevent RGB squaring and outer outline alpha clipping across Godot 4.2–4.4 renderers. Read the technical postmortem: [Why passing `TEXTURE` into a helper function breaks in Godot 4.3 (and how we fixed 4 2D pixel shaders)](https://merx-studio.itch.io/torchlit-2d/devlog/1902735/why-passing-texture-into-a-helper-function-breaks-in-godot-43-and-how-we-fixed-4-2d-pixel-shaders).

> **Need the Full Pack?**
> - **TorchLit 2D Pro** (24 Shaders · 72 Presets + Godot Demo — **`$3.00` Launch Sale `-57%`**, Reg `$6.99`): https://merx-studio.itch.io/torchlit-2d
> - **3-in-1 2D Shader & Tool Mega-Bundle (`$9.99`)** (TorchLit 2D Pro + SpriteJuice Lab + TileForge Lab): https://itch.io/s/247516/ultimate-2d-normal-lit-shader-mega-bundle-3-pro-packs

## Included (MIT Licensed — Free for Commercial & Personal Games)
1. `01_hit_flash.gdshader` — White Crit · Red Damage · Gold Parry
2. `02_pixel_outline.gdshader` — Ink Black · Gold Loot · Cyan Select
3. `03_metallic_glint.gdshader` — Steel Blade · Royal Gold · Arcane Silver
4. `04_torch_rim_light.gdshader` — Amber Dungeon · Blue Moonlight · Emerald Crypt
5. `05_pixel_dissolve.gdshader` — Ember Burn · Frost Shatter · Void Decay
6. `06_hologram_ghost.gdshader` — Cyan Sci-Fi · Emerald Spirit · Crimson Echo

Plus **18 drop-in `.tres` presets** in [`addons/torchlit_2d/presets/`](./addons/torchlit_2d/presets).

## Quickstart
1. Copy `addons/torchlit_2d/` into your project at `res://addons/torchlit_2d/`.
2. Drag any `.tres` preset from `res://addons/torchlit_2d/presets/` onto a `Sprite2D` → **CanvasItem → Material**.
3. Tweak parameters directly in the Inspector or animate them via `Tween` / `AnimationPlayer`.

## Full Pro Pack Overview (24 Shaders · 72 Presets · Gallery Demo)
**TorchLit 2D Pro** adds 18 production shaders (Pixel Water, Wind Sway, 4-Slot Palette Swap, Shockwave Ring, Glitch Aberration, Status Aura, Retro CRT, Torch Vignette, Squash & Stretch, Drop Shadow, Wall X-Ray, Pixel Fire, Energy Shield, Pixel Teleport, Enchant Shimmer, Day/Night Tint, Petrify Stone, Normal Spec Boost), 72 total `.tres` presets, and a runnable Godot 4 Gallery Demo:
- **TorchLit 2D Pro (`$3.00` Launch Sale `-57%`, Reg `$6.99`):** https://merx-studio.itch.io/torchlit-2d
- **3-in-1 2D Shader & Tool Mega-Bundle (`$9.99`):** https://itch.io/s/247516/ultimate-2d-normal-lit-shader-mega-bundle-3-pro-packs
- **Technical Devlog (Godot 4.3 Shader Postmortem):** https://merx-studio.itch.io/torchlit-2d/devlog/1902735/why-passing-texture-into-a-helper-function-breaks-in-godot-43-and-how-we-fixed-4-2d-pixel-shaders

## License
Released under the [MIT License](./LICENSE).
