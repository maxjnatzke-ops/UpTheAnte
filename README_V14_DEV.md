# Up the Ante — Character & Enemy Overhaul Development Candidate

This candidate is based on the uploaded `Up_The_Ante_v13_1_Fix.zip` project tree.
It is **not a final v14 release**: the available environment does not contain the Godot
4.7 runtime/editor, so in-engine validation has not been performed.

## Changes in this candidate

### Player presentation
- Reworked `character/third_person.gd` into a more detailed casino gunslinger:
  tailored dark coat, burgundy waistcoat, ivory shirt, gold lapel piping,
  tie and buttons, fedora with band and card pin, face details, belt buckle,
  cartridge loops, cross-draw holster, articulated-looking sleeves, gloves,
  tailored trousers, and gold-trimmed boots.
- Expanded the procedural animation pass with idle breathing, strafe lean,
  stride, jump/fall leg poses, slide posture, landing squash, weapon recoil,
  reload and weapon-swap reactions, and hit flinch.
- Preserved the existing V toggle and shoulder-camera implementation.

### Enemy roster and presentation
- Added **Card Shark**: fast melee attacker with twin razor-card blades and a
  forward lunge.
- Added **Roulette Gunner**: armored ranged enemy firing a seven-shot spread.
- Added **Velvet VIP**: support enemy that restores nearby enemy health and
  signals healing with a pulse.
- Added **Jackpot Jester**: agile showman with a three-projectile attack.
- Added **Chip Colossus**: slow, high-health melee bruiser.
- Added procedural idle/movement cadence and distinct lean/bob personality
  for the new types; retained the existing enemy weak-point, health bar,
  hit reaction, damage, and death systems.

### Encounter integration
- Updated `floor_manager.gd` wave compositions and random enemy pool so the
  new types appear in normal encounters, including the final room.

## Files changed
- `character/third_person.gd`
- `enemy.gd`
- `floor_manager.gd`
- `VERSION.txt`

## Validation status
- Static review: performed for the edited scripts and referenced resource paths.
- Runtime/editor test: **not performed** (Godot executable unavailable).
- Before treating this as v14, open the project in Godot 4.7.2 and verify:
  1. Project imports and launches without script errors.
  2. V toggles between first- and third-person views.
  3. The player model renders correctly from all sides and animations do not
     interfere with weapon firing, reloading, or switching.
  4. All five new enemy types spawn and can be defeated.
  5. Card Shark lunge, Roulette Gunner spread, and Velvet VIP healing work.
  6. Reward transitions, Ante scaling, House Exchange purchases, and saved
     upgrades still work.
