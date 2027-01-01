# Lost Worlds of Bharat: The Last Seed

A self-contained, offline, third-person fantasy adventure for Godot 4.3. Android is the first target (landscape orientation); the project can also be run on desktop for development and testing.

## Visual production pass included in this revision

### Original characters

- **Aarav** is now a modular stylized 3D adventurer rather than a capsule placeholder. His model includes a shaped tunic, trousers, boots, backpack, scarf, pendant, hair silhouette, ears, eyes, brows, nose, smile and face accents.
- **Kiri** is now a floating leaf-fox spirit with a face, leaf ears, a three-plume tail, forehead seed, halo and orbiting sparks.
- Both characters are built from reusable, editable 3D mesh components in `scripts/character_art.gd`.
- Character motion is animated procedurally through separate body, arm, leg, head, scarf and tail pivots. This is a lightweight first-pass animation rig; it is not yet a Blender skeletal rig or a hand-keyed animation set.
- The enemy memory wisps have a body, glowing core, eyes, wings and a larger guardian crown.

### World and materials

- Original tiling textures: ground, sandstone, bark, woven cloth and leather grain. Aarav’s outfit uses subtle fabric texture rather than flat color alone.
- Original app icon and landscape boot splash are included as `icon.png` and `splash.png`.
- More layered trees, branches, canopy clusters, ferns, mossy rocks, glowing mushrooms, lanterns, a carved gate, river/tide pools, biome props and the Great Vriksha focal point.
- Warm/cool directional lighting, distance fog, restrained glow, floating fireflies, animated memory seeds, altar orbs and portal rings.
- Mobile-friendly lighting choices: decorative point lights do not cast shadows; the main directional light provides the key shadow.

### Audio and interface

- Original synthesized ambient music loop and original sound effects in `assets/audio/`.
- Styled title card, HUD, story caption, prompt label and touch buttons.
- Android orientation is set to landscape.

## Character previews

Open these scenes in Godot to view the character models independently:

- `scenes/characters/aarav_preview.tscn`
- `scenes/characters/kiri_preview.tscn`

The preview scenes generate the model in the editor using `scripts/character_preview.gd`. Change `character_kind` in the Inspector to switch the preview character.

## Run locally

1. Install Godot 4.3 Standard (not .NET).
2. Open `project.godot` in Godot and allow the editor to import textures and audio.
3. Press F6/F5 or use Project > Run.

Desktop controls:

- WASD / Arrow keys: move
- Space: jump
- E: interact with the memory altar
- F: attack
- Q: Nature Pulse

On Android, use the on-screen movement and action controls.

## How to play

1. Explore the current world and collect all three memory seeds.
2. Find the memory altar and press ACT/E.
3. Repeat the three-symbol sequence shown on screen using JUMP, PULSE and HIT.
4. Defeat memory wisps with HIT/F or Nature Pulse/Q.
5. Enter the glowing gate to reach the next world.
6. Restore all five worlds to complete the story.

## Build APK with GitHub Actions

1. Push the contents of this project folder to a GitHub repository (the workflow is under `.github/workflows/android-apk.yml`).
2. Open **Actions** and run **Build Android APK**, or push a commit to `main`/`master`.
3. Download the `LostWorldsOfBharat-Android` artifact from the completed workflow run.

The workflow exports a debug APK for device testing. For Play Store distribution, configure a private release keystore and signing secrets, update the Android export preset, and build a signed release APK/AAB. Never commit a keystore or passwords to the repository.

## Scope and production status

This is a richer playable vertical-slice art pass on the existing five-world prototype. Aarav and Kiri are custom assembled 3D mesh characters with procedural pivot animation, not imported sculpted GLB models with a production skeletal rig. The world props are procedural mesh assemblies and the textures/audio in this project are original local assets.

Before a public release, the project still needs an actual Godot editor/runtime test, Android device profiling, animation polish, more distinct per-world mechanics, accessibility review, full QA and a signed store build. The current environment did not have the Godot executable or export templates, so an APK was not compiled here. The project has been checked for resource presence, workflow YAML validity and basic GDScript bracket/string balance, but this is not a substitute for Godot parsing and device runtime QA.
