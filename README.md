# Deathrace 2

A round-based multiplayer minigame for **OpenRA** — buy units, fight in randomized arenas, and capture flags to win.

![Map Preview](assets/map.png)

## About

Deathrace 2 is a custom game mode built on the OpenRA engine (Red Alert). Four players compete across three rounds: purchase units from a shop, battle in procedurally generated terrain, and capture flags for victory points. The player with the most round wins takes the match.

## Features

- **Unit Shop** — Buy units before each round using trigger-based shop quadrants
- **Randomized Battlefields** — Procedural tile placement with cover and obstacles
- **Capture the Flag** — 4-flag system with team ownership tracking
- **Lighting Effects** — Ambient fade transitions between rounds
- **Limited Lives** — Jeep respawn system with per-player life counters
- **HUD** — Real-time lives and kill display for all players
- **AI Factions** — Neutral factions (France, Germany, England, Russia, Ukraine) populate the world

## Tech Stack

- **Engine:** OpenRA (Red Alert mod SDK)
- **Scripting:** Lua (OpenRA Lua API)
- **Data:** YAML rules, weapons, sequences
- **Sprites:** Westwood `.shp` format
- **Audio:** `.aud` / `.wav`

## Project Structure

```
├── src/
│   ├── Basics.lua          # Entry point & round orchestration
│   ├── mission.lua         # Per-frame tick & player init
│   ├── Round1.lua          # Round 1 legacy shop triggers
│   ├── Round2.lua          # Round 2 legacy shop triggers
│   ├── Round3.lua          # Round 3 legacy shop triggers
│   └── lib/
│       ├── Player.lua      # Player state & jeep management
│       ├── UnitShop.lua    # Trigger-based unit purchasing
│       ├── UnitData.lua    # Unit catalogue (prices, types)
│       ├── Battlefield.lua # Map tile generation
│       ├── FlagManager.lua # CTF system
│       ├── SpawnManager.lua# Respawn logic
│       ├── Lighting.lua    # Ambient light effects
│       ├── HUD.lua         # Mission text display
│       └── Utils.lua       # Shared helpers
├── assets/
│   ├── map.yaml            # OpenRA map definition
│   ├── Rules.yaml          # Custom unit/terrain rules
│   ├── Weapons.yaml        # Custom weapon definitions
│   ├── Sequences.yaml      # Sprite animation sequences
│   ├── dr_*.yaml           # Deathrace-specific overrides
│   └── *.shp               # Westwood sprite assets
└── docs/
    └── README.md           # Technical documentation
```

## Installation

1. Install [OpenRA](https://www.openra.net/download/)
2. Copy this folder into your OpenRA map directory:
   - **Windows:** `%APPDATA%/OpenRA/maps/ra/`
   - **macOS:** `~/Library/Application Support/OpenRA/maps/ra/`
   - **Linux:** `~/.config/openra/maps/ra/`
3. Launch OpenRA, go to **Multiplayer → Create Game**, and select "Deathrace 2" from the map list.

## Credits

Created by **Pinkthoth/Materia**.

## License

This project is a custom map/mod for OpenRA. OpenRA is licensed under GPLv3.
