# 🐾 Monster Meadow RPG (petbattle)

A complete virtual pet RPG in a single HTML file — pet care, farming, a dynamic
trading market, turn-based PvP battles, evolutions, and a simulated social world,
wrapped in a chunky cartoon UI over an animated neon-space background.

## Features

- **50 collectible species** with 5 evolution stages (levels 1 → 5 → 20 → 40 → 60)
- **Real-time simulation** — stats decay over 6 real hours, crops grow from
  10 minutes to 24 hours, daily reward every 24h; progress continues offline
  (timestamp-based, saved to localStorage)
- **Energy system** — every action costs energy; recover by feeding or sleeping
- **Tiered farming** (6 seeds, level-gated) + player market with simulated traders
- **Pokémon-style battles** — matchmaking, 4 move slots, skill learning/forgetting
- **Social tab** — leaderboard, inspectable friends, live global chat
- Mock "watch ad" boosters for instant crop growth and energy

## Run locally

```
npm start          # serves on http://localhost:3000
```

Or just open `index.html` in a browser — no build step, no dependencies.

## Monster art pack (optional)

`monster-sprites/generate.sh` generates 250 sprites (50 species × 5 stages) with
Nano Banana via the Gemini CLI, sliced by `slice.ps1` into
`monster-sprites/m{species}_s{stage}.png`. The game auto-detects the pack and
falls back to emoji sprites when it's absent. Requires a `GEMINI_API_KEY` with
image quota (billing enabled).
