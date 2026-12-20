PSX TREES
=========
27 low-poly PS1-style trees and foliage pieces by Gravy Assets (gravyassets.itch.io).

WHAT'S IN THE ZIP
  Models/      one .glb per model (Y up, textures embedded), ready for Godot, Unity (glTFast) and Blender
  Textures/    the 26 PNG textures (64x128 bark, 128x128 leaf cards) if you want to re-texture
  Previews/    a small render of each model
  PSX_Trees.blend   every model in one Blender file
  PSX_Trees_sheet.png  all models on one sheet

THE LOOK
  - Very low poly: 6 to 758 triangles per model. One object per model, at most two materials (bark + leaves).
  - Tiny textures with a 16-colour palette, Bayer dither and hard alpha. Use Nearest filtering.
  - Leaves are alpha-clip cards, drawn double-sided. Bark is single-sided and every branch end is capped.
  - Every branch is attached to its tree, leaves grow from twig tips, and no leaf or twig clips through bark.
  - Origin at the base of each model, trunks sink slightly into the ground.

USING THEM IN GODOT
  1. Drop the .glb files into your project.
  2. In the import settings keep textures at Nearest filtering; turn mipmaps off for the full PS1 shimmer.
  3. For forests, use a MultiMeshInstance3D. Swap to psx_billboard_oak / psx_billboard_pine beyond ~60 m.

USING THEM IN UNITY
  Import with glTFast (or UniGLTF), set the textures' Filter Mode to Point.

MODELS
  psx_oak                 507 tris    6.7 m   ~6 m oak
  psx_oak_large           603 tris    8.2 m   ~8.5 m spreading oak
  psx_maple_autumn        507 tris    6.2 m   ~6 m maple in autumn
  psx_birch               306 tris    7.4 m   clump of three birches, ~6 m
  psx_willow              382 tris    4.0 m   weeping willow, ~5 m
  psx_poplar               88 tris    9.5 m   ~9 m Lombardy poplar
  psx_pine                612 tris    9.5 m   ~9 m pine, bare lower trunk
  psx_spruce              310 tris    7.5 m   ~7 m spruce to the ground
  psx_pine_small          396 tris    4.1 m   ~3.6 m young pine
  psx_dead                445 tris    6.0 m   ~4.5 m dead tree
  psx_sapling              71 tris    2.7 m   ~2 m sapling
  psx_bush                130 tris    1.8 m   ~1.3 m shrub
  psx_bush_low             44 tris    0.7 m   low round shrub
  psx_dead_bush            18 tris    1.1 m   dead twiggy bush
  psx_fern                  8 tris    0.8 m   fern clump
  psx_grass                 6 tris    0.5 m   grass tuft
  psx_stump               118 tris    0.5 m   tree stump
  psx_log                  54 tris    0.9 m   3 m fallen log
  psx_billboard_oak         6 tris    6.0 m   far-distance oak impostor (3 crossed cards)
  psx_billboard_pine        6 tris    8.0 m   far-distance pine impostor (3 crossed cards)
  psx_oak_bare            758 tris    7.1 m   ~6.5 m leafless winter oak
  psx_cherry_blossom      562 tris    6.3 m   ~5.5 m cherry in blossom
  psx_pine_snow           282 tris    8.0 m   ~7.5 m snow-covered pine
  psx_pine_dead           460 tris    7.2 m   ~7 m dead pine snag
  psx_palm                107 tris    8.6 m   ~7.5 m coconut palm
  psx_hedge                76 tris    1.3 m   2 m clipped hedge section
  psx_tree_fallen         284 tris    2.7 m   ~6 m wind-thrown tree with its root plate

LICENSE
  CC0 1.0 Universal (public domain). Use them in anything, commercial or not, change them, no credit needed.
  Credit to Gravy Assets is appreciated but not required. https://creativecommons.org/publicdomain/zero/1.0/
