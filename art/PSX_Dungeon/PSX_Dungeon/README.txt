====================================================================
  PSX DUNGEON - MODULAR BUILDING SET, TUNNELS & PROPS
  105 LOW-POLY ASSETS | 22 PS1-STYLE 128x128 TEXTURES
====================================================================

A gritty PS1-style dungeon, catacomb and cavern kit for Godot, Unity,
Unreal Engine and Blender.

- 22 original 128x128 indexed-colour textures (nearest-neighbour
  filtering, no dithering), matte PS1-style materials
- Baked vertex colours ('Col') for that Gouraud-shaded PS1 look
- Glowing fire, embers and candle flames use emissive materials
- Flat-shaded, triangulated, clean geometry, real-world metric scale

--------------------------------------------------------------------
  MODULAR SNAP GRID (METRIC)
--------------------------------------------------------------------
- Grid cell size:      4.0m x 4.0m (half walls: 2.0m)
- Wall height:         3.0m (core thickness 0.50m, plinth/cornice 0.60m)
- Floors:              walkable top surface at Z = 0.0m
- Ceilings / vaults:   place at Z = 3.0m
- Tunnel pieces:       walkable floor at Z = 0.0m, 4.0m centre to centre
- Wall sconces/props:  backplate flush at Y = 0.0m (projects toward -Y)
- Doors:               hinge pivot at X = 0.0m (1.20m x 2.20m)
- Hanging props:       origin at the ceiling hook (place at Z = 3.0m)

--------------------------------------------------------------------
  MOVING PARTS
--------------------------------------------------------------------
- PROP_TreasureChest:  child 'PROP_TreasureChest_Lid', hinged on the
                       back edge. Rotate on its local X axis to open.
- PROP_FloorLever:     child 'PROP_FloorLever_Handle', pivots on the
                       axle. Rotate on its local X axis.
- PROP_MineCart:       4 child wheels 'PROP_MineCart_Wheel_*', each
                       centred on its axle. Spin on local Y.
- PROP_DungeonDoor, PROP_IronCellDoor: pivot on the hinge.
- PROP_PortcullisGate: origin at the bottom, slides up/down.
- PROP_Coffin:         child 'PROP_Coffin_Lid' (slide or lift).
- PROP_Trapdoor:       child 'PROP_Trapdoor_Door', hinged on its +Y
                       edge. Rotate on its local X axis.
- PROP_PressurePlate:  child 'PROP_PressurePlate_Plate', sinks on -Z.
- DNG_Wall_SecretDoor: child 'DNG_Wall_SecretDoor_Door', a 1.2m stone
                       section hinged at X = -0.6. Rotate on local Z.
- TUN_Stone_Gate:      child 'TUN_Stone_Gate_Bars', slides up on Z.
- Flames:              every flame is its own child part ('<name>_Flame',
                       or _Flame_1, _Flame_2 ...) pivoted at its base,
                       with a looping 2 s flicker animation (stepped
                       scale and sway) in the GLB and FBX files. Play
                       it on loop in Godot or Unity. Unreal imports the
                       flames as separate meshes without the clip.
In the .blend the multi-part pieces are collection assets.

--------------------------------------------------------------------
  PLACEMENT NOTES
--------------------------------------------------------------------
- PROP_HangingCage:    origin at the ceiling hook (Z = 0), hangs down.
- PROP_Cobweb_Corner:  origin at the upper inside corner; the walls
                       are the X = 0 and Y = 0 planes, web hangs into
                       +X / -Y. PROP_Cobweb_Span: origin between its
                       two anchors, 1.4m apart along X.
- PROP_HandTorch:      origin at the butt of the handle (+Z up).
- PROP_RubbleWallSpill: flat back at Y = 0 against any wall.
- DNG_Floor_SpikePit:  4m floor tile, 2m x 2m pit, 1.2m deep.
- DNG_Wall_Cracked:    looks like DNG_Wall_Stone with loose bricks;
                       swap it for DNG_Wall_Ruined when it breaks.
- TUN_Rail_*:          mine cart track on the same 4m grid, centred
                       on the tile, sleepers on Z = 0. Ends leave at
                       the middle of a tile edge, so pieces snap end
                       to end. Corner: in at -Y, out at +X (fits
                       TUN_Cave_Corner). Junction fits
                       TUN_Cave_TJunction, Cross fits TUN_Cave_Cross,
                       Slope fits TUN_Stone_Slope. Straight_Half is
                       2m long. Set PROP_MineCart at Z = 0.13 and
                       turned 90 degrees to sit its wheels on the rails.
- PROP_TreasureChest:  hollow, heaped with coins when the lid opens.

--------------------------------------------------------------------
  DEMO LEVEL
--------------------------------------------------------------------
- Blender: open the 'Demo_Dungeon' scene in PSX_Dungeon.blend.
- Any engine: GLB/Demo_Dungeon.glb (pieces, props and point lights).
  The furnished hall, its entry corridor running into the tunnel
  network, and a trap corridor with the spike pit, pressure plate,
  cracked wall, secret door and the gated tunnel.

--------------------------------------------------------------------
  COLLISION
--------------------------------------------------------------------
- Unreal: use FBX_Unreal/. Every model carries simple convex
  UCX_ collision (walls, floors and tunnels as several boxes, props
  as one hull); Unreal picks it up on import.
- Unity: on the model's import settings tick 'Generate Colliders'
  (mesh colliders). Triangle counts are low enough for that.
- Godot: in the Advanced Import Settings add a physics body to each
  mesh (Trimesh for pieces, Convex for props).

--------------------------------------------------------------------
  01_BUILDINGS (walls, pillars, floors, ceilings, stairs, traps) (28)
--------------------------------------------------------------------
  - DNG_Wall_Stone               |    96 tris | 4.00 x 0.60 x 2.98 m
  - DNG_Wall_Mossy               |   108 tris | 4.00 x 0.60 x 2.98 m
  - DNG_Wall_Half                |    72 tris | 2.00 x 0.60 x 2.98 m
  - DNG_Wall_Archway             |   492 tris | 4.00 x 0.64 x 2.98 m
  - DNG_Wall_Doorframe           |   240 tris | 4.00 x 0.62 x 2.98 m
  - DNG_Wall_Portcullis          |   564 tris | 4.00 x 0.68 x 2.98 m
  - DNG_Wall_CellBars            |   412 tris | 4.00 x 0.60 x 2.98 m
  - DNG_Wall_Alcove              |   408 tris | 4.00 x 0.72 x 2.98 m
  - DNG_Wall_GrateDrain          |   492 tris | 4.00 x 0.65 x 2.98 m
  - DNG_Wall_Ruined              |   172 tris | 4.00 x 1.19 x 2.98 m
  - DNG_Corner_Pillar            |    96 tris | 0.80 x 0.80 x 2.98 m
  - DNG_Pillar_Column            |   120 tris | 0.88 x 0.88 x 2.98 m
  - DNG_Pillar_Broken            |   116 tris | 1.86 x 1.21 x 1.64 m
  - DNG_Floor_Flagstone          |    12 tris | 4.00 x 4.00 x 0.22 m
  - DNG_Floor_Mossy              |    48 tris | 4.00 x 4.00 x 0.23 m
  - DNG_Floor_Grate              |   276 tris | 4.00 x 4.00 x 0.64 m
  - DNG_Floor_SewerChannel       |    72 tris | 4.00 x 4.00 x 0.60 m
  - DNG_Floor_Rubble             |    96 tris | 4.00 x 4.00 x 0.57 m
  - DNG_Ceiling_Flat             |    84 tris | 4.00 x 4.00 x 0.42 m
  - DNG_Ceiling_Vault            |   576 tris | 4.00 x 4.00 x 1.45 m
  - DNG_Vault_EndCap             |    68 tris | 4.00 x 0.56 x 1.38 m
  - DNG_Stairs_Straight          |   408 tris | 4.10 x 4.10 x 3.90 m
  - DNG_Stairs_Half              |   168 tris | 2.02 x 2.03 x 1.82 m
  - DNG_Arch_Bridge              |   408 tris | 4.04 x 3.60 x 1.70 m
  - DNG_Arch_Rib                 |   468 tris | 4.00 x 0.60 x 2.98 m
  - DNG_Floor_SpikePit           |   548 tris | 4.00 x 4.00 x 1.44 m
  - DNG_Wall_SecretDoor          |   252 tris | 4.00 x 0.60 x 2.98 m
  - DNG_Wall_Cracked             |   552 tris | 4.00 x 0.98 x 2.99 m

--------------------------------------------------------------------
  02_PROPS (lighting, doors, loot, furniture, prison, traps, cobwebs, rubble) (45)
--------------------------------------------------------------------
  - PROP_WallSconce_Torch        |   480 tris | 0.22 x 0.43 x 0.69 m
  - PROP_WallSconce_Candle       |   748 tris | 0.47 x 0.36 x 0.54 m
  - PROP_WallSconce_CageLantern  |   520 tris | 0.27 x 0.55 x 0.67 m
  - PROP_StandingBrazier         |   784 tris | 0.85 x 0.85 x 1.11 m
  - PROP_IronChandelier          |  1916 tris | 1.30 x 1.37 x 1.13 m
  - PROP_DungeonDoor             |   228 tris | 1.21 x 0.25 x 2.20 m
  - PROP_IronCellDoor            |   196 tris | 1.20 x 0.13 x 2.19 m
  - PROP_PortcullisGate          |   228 tris | 1.90 x 0.08 x 2.46 m
  - PROP_TreasureChest           |   780 tris | 1.11 x 0.68 x 0.61 m
  - PROP_WoodenBarrel            |   152 tris | 0.61 x 0.64 x 0.90 m
  - PROP_SupplyCrate             |   300 tris | 0.95 x 0.95 x 0.92 m
  - PROP_StoneSarcophagus        |   104 tris | 1.24 x 2.34 x 1.00 m
  - PROP_StoneAltar              |   132 tris | 2.02 x 1.13 x 1.12 m
  - PROP_WallBanner              |   108 tris | 1.60 x 0.14 x 1.76 m
  - PROP_WallChains              |  1044 tris | 0.68 x 0.18 x 1.04 m
  - PROP_FloorLever              |   136 tris | 0.52 x 0.68 x 0.42 m
  - PROP_WoodTable               |   120 tris | 1.85 x 0.90 x 0.79 m
  - PROP_WoodBench               |    48 tris | 1.56 x 0.42 x 0.46 m
  - PROP_SkullPile               |   616 tris | 0.92 x 0.77 x 0.39 m
  - PROP_DungeonLadder           |   272 tris | 0.66 x 0.12 x 3.22 m
  - PROP_MineCart                |   456 tris | 1.41 x 0.92 x 0.85 m
  - PROP_RubblePile_Large        |   582 tris | 2.98 x 2.10 x 1.41 m
  - PROP_RubblePile_Small        |   302 tris | 1.50 x 1.13 x 0.59 m
  - PROP_RubbleWallSpill         |   485 tris | 2.89 x 1.72 x 1.48 m
  - PROP_FallenBlocks            |   230 tris | 1.58 x 1.18 x 0.68 m
  - PROP_BrokenBeam              |   144 tris | 2.04 x 0.63 x 0.34 m
  - PROP_HandTorch               |   252 tris | 0.08 x 0.10 x 0.56 m
  - PROP_Keys                    |   280 tris | 0.29 x 0.22 x 0.01 m
  - PROP_GoldPile                |   640 tris | 0.91 x 0.59 x 0.21 m
  - PROP_Bottles                 |   248 tris | 0.29 x 0.25 x 0.29 m
  - PROP_BookScrolls             |   172 tris | 0.56 x 0.44 x 0.06 m
  - PROP_Sacks                   |   256 tris | 0.94 x 0.56 x 0.77 m
  - PROP_Urns                    |   424 tris | 0.80 x 0.76 x 0.56 m
  - PROP_StrawBed                |   144 tris | 1.91 x 0.86 x 0.47 m
  - PROP_Bucket                  |   136 tris | 0.34 x 0.33 x 0.46 m
  - PROP_HangingCage             |   916 tris | 0.90 x 0.90 x 2.36 m
  - PROP_Stocks                  |   288 tris | 1.50 x 0.40 x 1.62 m
  - PROP_Coffin                  |   112 tris | 2.00 x 0.64 x 0.44 m
  - PROP_PressurePlate           |    96 tris | 0.90 x 0.90 x 0.04 m
  - PROP_Trapdoor                |   220 tris | 1.30 x 1.30 x 0.08 m
  - PROP_Cobweb_Corner           |   540 tris | 0.78 x 0.78 x 0.87 m
  - PROP_Cobweb_Span             |   372 tris | 1.40 x 0.01 x 0.92 m
  - PROP_Bookshelf               |   932 tris | 1.61 x 0.40 x 2.04 m
  - PROP_WeaponRack              |   316 tris | 1.40 x 0.30 x 2.00 m
  - PROP_TortureRack             |   500 tris | 2.40 x 0.92 x 1.11 m

--------------------------------------------------------------------
  03_TUNNELS (vault junctions, sewers, catacombs, caverns, mine rails) (32)
--------------------------------------------------------------------
  - TUN_Vault_Corner             |  1084 tris | 4.03 x 4.03 x 1.45 m
  - TUN_Vault_TJunction          |  1252 tris | 4.04 x 4.02 x 1.45 m
  - TUN_Vault_Cross              |  1468 tris | 4.03 x 4.03 x 1.45 m
  - TUN_Sewer_Corner             |   108 tris | 4.00 x 4.00 x 0.60 m
  - TUN_Sewer_TJunction          |   120 tris | 4.00 x 4.00 x 0.60 m
  - TUN_Sewer_DeadEnd            |    96 tris | 4.00 x 4.00 x 0.60 m
  - TUN_Stone_Straight           |   516 tris | 2.40 x 4.00 x 2.98 m
  - TUN_Stone_Corner             |  1196 tris | 3.20 x 3.20 x 2.98 m
  - TUN_Stone_TJunction          |  1580 tris | 4.00 x 3.20 x 2.98 m
  - TUN_Stone_Cross              |  1964 tris | 4.00 x 4.00 x 2.98 m
  - TUN_Stone_Slope              |   140 tris | 2.40 x 4.01 x 4.48 m
  - TUN_Stone_CaveIn             |  1072 tris | 2.40 x 4.00 x 2.98 m
  - TUN_Stone_EndCap             |   508 tris | 2.40 x 4.00 x 2.98 m
  - TUN_Stone_Gate               |   816 tris | 2.40 x 4.00 x 2.98 m
  - TUN_Wall_TunnelMouth         |   396 tris | 4.00 x 0.64 x 2.98 m
  - TUN_Cave_Straight            |   436 tris | 3.20 x 4.00 x 3.18 m
  - TUN_Cave_Corner              |   812 tris | 3.60 x 3.60 x 3.18 m
  - TUN_Cave_TJunction           |   992 tris | 4.00 x 3.60 x 3.18 m
  - TUN_Cave_Cross               |  1172 tris | 4.00 x 4.00 x 3.18 m
  - TUN_Cave_Transition          |   360 tris | 4.00 x 0.60 x 2.98 m
  - TUN_Cave_WallRock            |   132 tris | 4.07 x 1.12 x 3.22 m
  - TUN_Floor_Stairwell          |   156 tris | 4.00 x 4.03 x 1.20 m
  - TUN_Floor_ShaftHole          |   144 tris | 4.00 x 4.00 x 0.34 m
  - TUN_Stairs_Spiral            |   484 tris | 3.92 x 3.92 x 3.68 m
  - TUN_Rail_Straight            |   432 tris | 1.00 x 4.00 x 0.13 m
  - TUN_Rail_Straight_Half       |   224 tris | 1.00 x 2.00 x 0.13 m
  - TUN_Rail_Corner              |   616 tris | 2.52 x 2.52 x 0.13 m
  - TUN_Rail_Junction            |   792 tris | 4.00 x 2.51 x 1.01 m
  - TUN_Rail_Cross               |   792 tris | 4.00 x 4.00 x 0.13 m
  - TUN_Rail_Slope               |   468 tris | 1.00 x 4.00 x 1.58 m
  - TUN_Rail_EndBuffer           |   520 tris | 1.10 x 4.20 x 0.62 m
  - TUN_Rail_Broken              |   492 tris | 1.50 x 4.00 x 0.36 m

Total: 46,719 triangles.

--------------------------------------------------------------------
  FOLDERS & FORMATS
--------------------------------------------------------------------
- Blender/PSX_Dungeon.blend   all 105 assets, textures packed, Asset Browser ready,
                              plus the Demo_Dungeon scene
- GLB/                        105 .glb files, textures and vertex colours embedded,
                              plus Demo_Dungeon.glb
- FBX/                        105 .fbx files, textures embedded
- FBX_Unreal/                 the same .fbx files with UCX_ collision
- OBJ/                        105 .obj + .mtl, textures from Textures/
- Textures/                   22 128x128 PNG textures
- Previews/                   contact sheets and example scenes

Unity / Unreal / Godot: keep texture filtering on Point / Nearest and
turn off mipmaps or compression for the crisp PS1 look.

See LICENSE.txt for usage terms.
