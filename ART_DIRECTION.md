# Lost Worlds of Bharat — Art Direction

## North star

Stylized cinematic 3D: warm, welcoming, expressive, mysterious and readable on a phone screen. The world should feel handcrafted rather than photorealistic.

## Visual language

- Rounded silhouettes with controlled angular accents for temples, ruins and ancient mechanisms.
- Warm sandstone, teal cloth, saffron fabric and soft gold details for Aarav.
- Turquoise, sea-glass, pale gold and dark teal for Kiri.
- Cool violet/purple for memory corruption; gentle green/gold for restored life.
- Important puzzle objects and interactables use a brighter emissive accent than the environment.
- Keep the central route visually readable and avoid putting large props in the player's movement lane.

## Aarav — character sheet

- Role: young explorer and player character.
- Silhouette: compact adventurer, large expressive head, layered tunic, backpack, scarf and boots.
- Palette: teal, saffron, warm leather, soft gold and natural skin tones.
- Signature item: glowing seed pendant that foreshadows the Great Vriksha.
- Motion language: energetic but gentle; arms and legs swing opposite each other; scarf follows motion with a slight lag.

## Kiri — companion sheet

- Role: memory spirit and guide.
- Silhouette: floating fox/leaf hybrid; large expressive eyes; leaf-shaped ears; three-plume tail.
- Palette: turquoise, mint, sea-glass, gold and pale glow.
- Motion language: soft hover, gentle roll, tail-plume sway and small orbiting sparks.

## Visual hierarchy for gameplay

1. Player and companion.
2. Collectible memory seeds, altar and portal.
3. Enemies and hazards.
4. Traversal platforms and puzzle mechanisms.
5. Decorative foliage and distant background silhouettes.

## Asset scaling / mobile guidance

- Keep decorative meshes simple and share materials where possible.
- Avoid real-time shadows on small decorative lights.
- Prefer emissive accents over many additional lights.
- Keep texture sizes modest and use tiling textures for large surfaces.
- Profile draw calls and GPU time on actual Android devices before adding more foliage.

## Current implementation note

The present models are assembled from editable Godot primitive meshes under separate pivots. This makes the first pass self-contained and easy to tune. The next professional art upgrade can replace the generated character roots with hand-sculpted Blender GLB models and a skeletal animation rig while keeping the same gameplay controller contracts.
