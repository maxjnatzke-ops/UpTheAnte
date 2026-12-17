# Card art: how to replace it

Every card's picture is one image file named after the card's id. No code changes needed.

## Where the game looks (first match wins)
1. `user://cards/<family>/<card_id>.png`  (also .webp .jpg .jpeg)
   Works on a finished build. Players and artists just drop files here.
   Windows: `%APPDATA%\Godot\app_userdata\Up_The_Ante\cards\<family>\`
   macOS: `~/Library/Application Support/Godot/app_userdata/Up_The_Ante/cards/<family>/`
   Linux: `~/.local/share/godot/app_userdata/Up_The_Ante/cards/<family>/`
2. `res://Cards/<family>/<card_id>.png|webp|jpg|jpeg`  (this folder, for the project)
3. A generated placeholder in the card's rarity colour, so a missing file never crashes the game.

## Rules for artists
- Portrait card, **3:5 ratio**. Recommended **720 x 1200 px** (minimum 360 x 600).
- Draw the whole card, border included. The game adds only the thin rarity edge and 3D thickness.
- PNG or WebP for transparency (rounded corners); JPG is fine for full-bleed art.
- Use the exact filename shown below. The name of the card is shown by the game, not baked in.

## Families and ids
- `tarot/` all 12 current cards (public-domain 1909 Rider-Waite-Smith scans):
  strength, the_chariot, wheel_of_fortune (720x1200 jpg), the_magician, the_empress, the_devil,
  death, the_sun, the_world, temperance, the_tower, justice (300x527 webp - replace with larger scans)
- `sports/`, `playing/`, `trading/`  reserved folders for the next card families (no cards yet)

## Testing your art without restarting
Press **F6** in game: art is reloaded and the inventory and reward cards refresh.
Cards already standing in the lobby keep their old picture until the next launch.
The console prints a one line report at start-up: how many cards use custom art vs placeholders.
