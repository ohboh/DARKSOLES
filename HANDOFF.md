# DARKSOLES — Developer Handoff

Snapshot updated **2026-12-23**, based on `main` commit `87b3fc7` (ahead of `origin/main` by 6 local commits). **Update this file only when the owner explicitly asks.** This is a reference for the next agent, not a standing backlog — ask what the owner wants to work on next.

## Start here

- Open `project.godot` in **Godot 4.8 stable** (`gl_compatibility` / Compatibility renderer).
  - Windows console binary: `C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe`
  - Configured entry scene: `game/scenes/main.tscn`
- **Mobile-first portrait game:** `540 × 1170` design resolution, `canvas_items` stretch, `pointing/emulate_mouse_from_touch=false`.
- Always check scene Inspector overrides in `main.tscn` and `player.tscn` before changing script defaults (e.g., `main.tscn` overrides `enemy_encounter_range = 0.45` and `true_psx_scale = 0.6`).
- **Title screen** displays a `"THIS IS A DEVELOPMENT BUILD"` warning. Beating the Layer 3 boss (**Fate Spinner**) transitions to the `"END OF DEV BUILD"` screen (`state == "dev_end"`).
- **Git discipline:** Commit locally on `main` after meaningful changes and report the full commit SHA; do **not** `git push` unless asked. Never stage `.godot/*`, `builds/`, `export_presets.cfg`, or unrelated `.import` diffs.

---

## Core loop, layers & transitions

- **`game/gameplay/run.gd`** manages run state, movement, encounters, damage, Dregs currency, pickups, merchants, boss rewards, dialogue, layer cards, transitions, dev commands, and HUD refresh. Best steps persist in `user://descent.cfg`.
- **`game/world/dungeon.gd`** & **`game/world/corridor.gd`** stream procedural corridor tiles ahead of the player.
- Every layer starts with a **3-second full-screen title card** (just the layer name; movement pauses during it).

| Layer | Title Card | Environment & Door Style | Exit Transition |
|---|---|---|---|
| 0 | **THE GAOL** | Dark stone dungeon cells & halls (wooden/iron doors, no portcullises) | Long descending stairway |
| 1 | **THE SUMP** | Sewers, slanted sewage channels, portcullis doors only | Drains into river mouth/bridges leading to Underwood |
| 2 | **THE UNDERWOOD** | Flat underground dark-fantasy forest with curved/straight dirt trail & cave-moss star ceiling | Sinkhole pit opens on boss tile (jump in) |
| 3 | **THE UNDERGLOOM** | Underground mushroom forest (towering varied-scale mushrooms, floor fog, cave-moss star ceiling) | Boss defeat triggers **END OF DEV BUILD** |

- **Post-boss respite (`boss_reward`):** Choose between **Body** (ATK / HP / SPD), **Fortune** (Charm / Luck), or **Rest** (Full HP).
- **Movement & combat:** Auto-forward along corridor; tap left/center/right at junctions. Enemy windups use timing rings.
  - **Hold-to-block Shield:** Raising the shield holds indefinitely; cooldown starts on release or when absorbing a hit.
  - **Quick-duck:** Swipe left/right/down (touch) or `A`/`D`/`S` / Arrow keys (keyboard) to dodge fast unblockables with a tight timing window.
  - **Arm loss:** At `hp <= arm_loss_health` (default `2`), the player loses their left arm and left-hand actions until buying a **Prosthetic** from a merchant.
  - **Talk:** Replaces combat slots with **Plead / Reason / Threaten**. One attempt per foe; sparing fades the foe out, failing provokes a 3-hit heavy flurry.
  - **Merchants:** Use **Dregs** currency (icon: `Dust.png`) to buy supplies, stats, weapons, or Prosthetic arm. Threatening turns them hostile (except **Little Belle**, who flees).

---

## Current enemy roster (`game/world/dungeon.gd`)

- **Global rare spawn (all layers):** **Jewel Beast** (`beast`, 4 HP, drops Dregs per hit; `1.8%` chance, capped at `2` per run, min 30 tiles apart).
- **`enemy_type` checks:** `is_undead()` and `is_beast()` helper methods were removed — `run.gd` checks `enemy_type` directly:
  - `Banish` (Stick Cross): oneshots `undead` (heavy damage + stun on undead bosses).
  - `Fireball` + **BURNING** DoT (Dusty Tome): **2× damage** to `beast` enemies.

| Layer | Common Pool | Chest Ambush | Merchant (Hostile) | Boss |
|---|---|---|---|---|
| **0 — THE GAOL** | Skeleton, Slime, Wraith, Bandit, Spider (2 variants), Undead | Bloody Bone | The Prophet (`prophet_enemy`) | **Bone Golem** (2 phases) |
| **1 — THE SUMP** | Sewer Roach, Sump Ghoul *(green via `hue_shift = 1.35`)*, Lizardman, Sump Crawler *(+Swamp Worm)*, Foaming Mold *(Flux)*, Mire Toad *(+Storm Seeker)*, Sewer Crab *(Coral Crab / Tide Bringer)*, Shrieker *(`ooze`)*, Sump Crocodile *(Sobec)*, Hect Eye *(`ooze`)*, Foot Stealer, Hippopotamus | Atlantis | The Sump Friar (`sump_merchant_enemy` / Magician Red) | **The Plague** (Phase 2: 3 side-by-side **Larva**) |
| **2 — THE UNDERWOOD** | Mandragora *(most common, weight `32`, 2 variants)*, Abyss Worm Green, Basilisk, Black Goat A, Blue Flicker Green, Chimera, Constrictor, Giant Hornet, Hydra, Treant *(rarer, weight `6`, `beast`)* | Constrictor | The Elder Tree (`forest_merchant_enemy`) | **Yggdrasil** (48 HP, periodically summons **Strangler Vines**) |
| **3 — THE UNDERGLOOM** | Fungi *(most common, weight `34`, varied scales/hues)*, Abyss Worm Purple, Blue Flicker, Blue Salamander, Doom Egg *(transforms into Doom Lotus)*, Gas Cloud *(`ooze`)*, Spore Roper, Poison Giant *(weight `12`)* | Spore Roper | Little Belle *(flees if threatened)* | **Fate Spinner** (42 HP — Prophet tie-in; ends dev build) |

- **Unused legacy scenes still in `game/enemies/`** (not in any active pool): `arch_demon`, `black_death`, `dire_wolf`, `frayed_one`, `fungus_folk`, `giant_maggot`, `grove_hag`, `rot_millipede`, `scarecrow`, `strangler_vine` *(standalone; Yggdrasil spawns inline)*, `wood_golem`.
- **`burn_fx.tscn` loading:** `enemy.gd` lazy-loads `res://game/enemies/burn_fx.tscn` via `ResourceLoader.exists()` + `load()` (never hard-`preload()`).

---

## Weapons, VFX & combat feel

- **4 implemented weapons** in `run.gd` (`WEAPONS` dict), 2 hands, **3 action slots**:
  - **Broken Sword** (`sword`): `Slash`, `Sword Parry`
  - **Shield** (`shield`): `Shield` (hold), `Shield Bash`, `Shield Parry`
  - **Dusty Tome** (`tome`): `Fireball` (launches from whichever hand holds the Tome via `weapons.cast_origin(projectile_hand, cam)` + applies **BURNING** DoT), `Mend`
  - **Stick Cross** (`cross`): `Banish`, `Prayer` (incremental HoT)
- **Fireball & BURNING VFX:** Uses `ElementalMagicFXFree` shaders (`art/ElementalMagicFXFree/assets/BinbunVFX_Vol2/ElementalMagicFX/shader/` — `area_glow.gdshader` includes a `pow(max(gradient, 0.0), 3.0)` GLES3 safety fix). Runtime `FastNoiseLite` was replaced with a pre-baked 64×64 seamless PNG at `game/rendering/vfx_fire_noise.png`. `art/retro_magic_fx_free` has been deleted.
- **Weapon preview:** `game/ui/weapon_preview.gd` renders the rotating pickup mesh inside a `SubViewport` synced to the main 3D viewport scale, bilinear filter, and ink-outline mode.
- **Hit feel:** Screen shake on hits/fireball/weak-to-fire, hit-stop support, and burning scorch glow (`burn_amount` in `illustration_body.gdshaderinc`) + `"  ·  BURNING"` on boss HP bars.

---

## Rendering, UI & performance

- **Visual modes** (in Pause menu):
  - **TRUE PSX** *(default)*: downscaled `SubViewport` (`true_psx_scale = 0.65` default, `0.6` override in `main.tscn`) + dither.
  - **PSX**: full-res viewport with post-process PSX dither.
  - **OFF**: Dark Fantasy without PSX dither.
  - **Bilinear: ON/OFF** *(default ON)*: independent toggle applying linear vs nearest filtering across dungeon, sprites, weapons, and `WeaponPreview`.
- **Hand-inked HUD** (`game/ui/`):
  - `hand_frame.gd` (`@tool`): scalable 9-slice frame using linear-filtered white ink borders (`Frame_05.png` on combat `Slot1..3`, `Frame_03.png` on other buttons, boss bar, and `ItemMenu`).
  - `action_icon.gd`: white icons from `art/icons/CoMiGoFantasyIcons/PNG_White/`:
    - `Slash`/`Sword`: `Sword-1.png`
    - `Sword Parry`/`Parry`: `Skill_20.png`
    - `Shield`: `Buckler.png`
    - `Shield Bash`: `Skill_30.png`
    - `Shield Parry`: `Skill_23.png`
    - `Fireball`: `Flame.png`
    - `Mend`: `Skill_16.png`
    - `Banish`: `Skill_25.png`
    - `Prayer`: `Skill_04.png`
    - `Plead`/`Reason`/`Threaten`: `Hand.png` / `Eye_Open.png` / `Skull.png`
    - Fallback: `Sparkles.png`
  - HUD accents: `Dust.png` for Dregs, `Boots_02.png` for steps counter.
- **Stutter & chunk-loading optimizations** (commit `414c632`):
  - `_boot_warmup_and_fade()` warms `Fireball` (`warmup()`) and a temporary `burn_fx` behind the black boot overlay for 2 process frames so shaders/particles compile before gameplay.
  - Junction turns and walking use `generate(1)` (no more 4-tile spike on turn commit), and discarded branch tiles drip-free 1/frame via `_free_queue`.
  - `PsxMaterial.merge_static_meshes()` batches static tile meshes; `dungeon.gd` now also keeps a **merged straight-hall chunk pool** (`_hall_pool`, warm target `6`, max `8`), warmed 1/frame during each layer's 3-second title card via `warm_hall_pool_step()`, and flushed on layer changes.
- **Dev commands** (`dev_hotkeys_enabled = true` on `run.gd`):
  - **Pause `DevPanel` sits ABOVE `PAUSED`** (`0.045`–`0.268`): Layer warps (`Gaol`, `Sump`, `Forest`, `Gloom`), `Boss`, `Merch`, `Reward`, `Boost`, `God: OFF/ON`, and downward **`Add Item +`** dropdown (touch-friendly `Panel`, NOT native `OptionButton`, listing Broken Sword, Shield, Dusty Tome, Stick Cross, Bloodied Wraps).
  - **Keyboard hotkeys:** `F1`–`F4` layers, `F5` Boss, `F6` Merchant, `F7` Boss Reward, `F8` Boost (+HP/arm/+20 Dregs), `F9`–`F12` item offers (Sword/Shield/Tome/Cross), `G` Godmode toggle.

---

## Android export & known gotchas

- **`export_presets.cfg` is gitignored** and uses `export_filter="resources"` with an **explicit `export_files` list** (keeps APK around ~40 MB instead of 831 MB).
  - **Critical:** Whenever you add a new `.gd`, `.tscn`, `.gdshader`, texture, or icon referenced by `game/`, **add it to `export_presets.cfg`** (or re-sync in the editor) and **reload/reopen the project** before exporting so an open Export dialog doesn't overwrite `export_presets.cfg` with an older in-memory list.
  - Previous missing-file symptoms: black screen (missing shaders/assets) or freezing right before enemies (missing `burn_fx.tscn` hard-preloaded by `enemy.gd`).
- **Known warning:** `res://art/mushrooms/textures/GMushrooms_Albedo.png` vs `Textures/GMushrooms_Albedo.png` case mismatch (harmless on Windows, worth normalizing for Linux/Android).
- **Godot exit warnings:** `--headless --quit-after` often prints `2`–`4 ObjectDB instances were leaked` from `godot_ai game_helper` / autoload teardown.

---

## Verification commands

```powershell
# Script check
& "C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe" --headless --path . --check-only --script res://game/gameplay/run.gd
# Smoke test
& "C:\Godot\Versions\4.8\Godot_v4.8-stable_win64_console.exe" --headless --path . --quit-after 6
```

---

## Planned next work (Pre-Pitch Roadmap — not yet implemented)

The owner is preparing a pitch build for game funds & publishers. Planned order/items (confirm with the owner before starting):

1. **Intro screen (Weapon Table + Entry Transition):**
   - Diegetic starting area where the player picks which weapons to bring from a table (optionally showing locked/shrouded silhouettes), followed by a short skippable push-in / descent into **THE GAOL** title card.
2. **More NPC interactions & side quests:**
   - Short, run-scoped encounters (e.g., cross-layer request from Gaol -> Sump, risky trade for HP/Dregs/arm, and stronger lore breadcrumbs connecting **The Prophet** -> **Fate Spinner**).
3. **Proper Tome animations + 3 new scuffed beginner-loot weapons:**
   - Replace placeholder Tome animations first.
   - New weapons (keep the desperate, cobbled-together starter-loot theme):
     - **Crossbow** *(ranged)* — cracked/twine-bound handbow, rusty bolts.
     - **Spiked Caestus** *(fast attacks)* — bloodied cloth wraps with bent nails/bolts.
     - **Cudgel** *(two-handed)* — cracked club/branch wrapped in wire/chain. *(Open design question: how left-arm loss interacts with a 2H weapon — clunky 1H penalty vs disabling heavy skill until Prosthetic — and skipping Left/Right hand choice on pickup.)*
4. **Full enemy & balance pass:**
   - Tune HP/TTK and pacing across all 4 layers (prioritizing the first 10–15 minutes in **The Gaol** and **The Sump**), accounting for `beast` fire weakness and `undead` Banish, and ensuring arm-loss survival feels tense rather than instant death.
5. **Pre-pitch cleanup:**
   - Decide whether to disable `dev_hotkeys_enabled` or gate it behind a reviewer/press cheat toggle before sending external publisher builds.

---

## Recent Git checkpoints (`main`)

- `87b3fc7` — Add fantasy icons imports and dev build 2
- `ebc8ec0` — Move dev commands above PAUSED in pause menu
- `414c632` — Pre-bake VFX fire noise, warm up shaders at boot, smooth turns, and pool merged halls
- `8012aa4` — Swap Shield/Bash/Parry icons and switch Dregs icon to Dust.png
- `8ac9bcf` — Style HUD with hand-drawn white fantasy frames and icons
- `c676fa3` — Lazy-load burn_fx.tscn in enemy.gd to avoid hard preload failure
- `88cce03` — Remove is_undead/is_beast helpers and check enemy_type directly
- `eba39f4` — Make beasts weak to fire, retype ooze/beast enemies, tint sump ghoul green
- `0a658b1` — Add mandragora to Underwood, lower treant weight, add poison giant to Undergloom
- `1f36a29` — Add dev godmode toggle and Add Item dropdown in pause menu
- `bf023eb` — Replace retro_magic_fx_free VFX with ElementalMagicFXFree fire effects
- `ba9ca93` — Launch fireball from whichever hand holds the tome
