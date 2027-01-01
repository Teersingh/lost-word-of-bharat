# Lost Worlds of Bharat: The Last Seed

A self-contained, offline, third-person fantasy adventure project for Godot 4.3. The environments, characters, props and effects are generated from procedural meshes and materials in GDScript. No paid assets or external downloads are required at runtime.

## Included

- Five connected worlds with distinct palettes and themed set dressing.
- Aarav (playable explorer) and Kiri (floating companion).
- Third-person camera and keyboard controls for desktop testing.
- Android on-screen movement, jump, interact, attack and Nature Pulse controls.
- Three memory seeds per world, an altar memory-sequence puzzle and a world gate.
- Memory wisps, melee attacks, Nature Pulse, health and respawn.
- A final guardian encounter, story dialogue and ending.
- Local save data for current world, collected seed count, altar state and health.
- Android export preset and GitHub Actions workflow.

## Run locally

1. Install Godot 4.3.1 Standard (not .NET).
2. Open `project.godot` in Godot.
3. Press F6/F5 or use Project > Run.

Desktop controls:

- WASD / Arrow keys: move
- Space: jump
- E: interact with the memory altar
- F: attack nearby memory wisps
- Q: Nature Pulse

On Android, use the on-screen controls.

## How to play

1. Explore the current world and collect all three glowing memory seeds.
2. Find the memory altar and press ACT/E.
3. Repeat the three-symbol sequence shown on screen using JUMP, PULSE and HIT.
4. Defeat memory wisps with HIT/F or Nature Pulse/Q.
5. Enter the glowing gate to reach the next world.
6. Restore all five worlds to complete the story.

The five altar sequences vary by world. The final world contains a stronger guardian.

## Build APK with GitHub Actions

1. Create a GitHub repository and push this folder to the `main` branch.
2. Open **Actions** and run **Build Android APK**, or push a commit to `main`.
3. Download the `LostWorldsOfBharat-Android` artifact from the completed workflow run.

The workflow exports a debug APK for device testing. For a Play Store release, configure a private release keystore and signing secrets, update the Android export preset, and build a signed release APK/AAB. Never commit a keystore or passwords to the repository.

## Important production note

This is a complete playable small-scope first edition with a full five-world progression loop, not a finished high-budget commercial art production. The game uses procedural primitive art and simple enemy behaviour. Before public release, test on real Android devices and improve character animation, sound, level-specific mechanics, accessibility, performance and art polish. The game source has not been compiled in this environment because the Godot executable and export templates are not available here.

Save data is stored locally in `user://last_seed_save.json`.
