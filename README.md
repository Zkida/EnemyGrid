# EnemyGrid

A clean, multi-class clickable enemy grid addon for **World of Warcraft: Forever** (`Interface: 16001`) styled with a Polestar-inspired Dusk UI.

## Features
- **Closest-5 Enemy Grid:** Displays the closest living enemies around you, sorted by valid XP targets first, then distance, then lowest HP%.
- **No-XP Gray-Out:** Automatically grays out enemies tapped by other players (`TAG`) or too low level for XP (`LOW`), with an option to hide them completely.
- **Per-Class Setup:** Auto-configures range checks, tracked debuff icons, pet/deadzone alerts, and 1-click spell presets for every class (`Hunter`, `Warlock`, `Mage`, `Priest`, `Druid`, `Shaman`, `Warrior`, `Rogue`, `Paladin`). Click actions save per class so alts never overwrite each other.
- **Quick-Target Click Controls:**
  - **Left-click:** Target (+ optional Auto Shot / Wand / Auto Attack)
  - **Right-click:** Target + Right-click spell (e.g. `Hunter's Mark`, `Corruption`, `Frostbolt`)
  - **Shift + Left-click:** Class action (e.g. `Hunter's Mark + /petattack` on Hunter)
  - **Ctrl + Left-click:** Target + Ctrl spell (e.g. `Concussive Shot`, `Polymorph`, `Taunt`)
- **Clean 3D World & Hover Spotlight:** Optionally hides floating enemy health bars (while preserving native Raid Target Icons like Skull/Diamond/Cross) and spotlights the exact mob in 3D when you hover its square.
- **Kiting & Pet Alerts:** Flashes alerts for *"Target needs to be in front of you"*, Hunter 8-yard deadzone, and low pet HP (`Mend Pet!` / `Health Funnel!`).
- **Minimap Button & Config UI:** Draggable minimap toggle button (Left-click toggle, Right-click settings) + `/eg` slash commands.

## Slash Commands
- `/eg` — Open Settings
- `/eg help` — Open Help & Controls
- `/eg toggle` — Show / hide the grid
- `/eg lock` — Lock / unlock dragging
- `/eg np` — Toggle Enemy Nameplates
- `/eg max <1-16>` · `/eg cols <1-8>` · `/eg size <44-96>`
- `/eg reset` — Reset grid position
