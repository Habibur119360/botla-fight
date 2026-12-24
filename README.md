# 🐼 BOTLA FIGHT 🥊

A 2.5D/3D-style street-fighting game for mobile and PC that runs in the browser. You play **Panda** or **Farabe** (1P vs Hard AI, or Online 2P via Room Code).

**▶ Play online:** https://Habibur119360.github.io/botla-fight/

![icon](icons/icon-192.png)

## Features
- 📱 Mobile touch controls + 💻 keyboard controls
- Best of 3 rounds, 60 sec timer, AI gets harder every round
- Punch, Kick, Block, Jump, and a **Special** energy blast (fill the purple bar)
- Hit sparks, screen shake, combos, K.O. animation
- **Installable app (PWA):** add to Home Screen, then it opens fullscreen like a real app and **works offline**

## Controls
| Action  | Mobile   | Keyboard     |
|---------|----------|--------------|
| Move    | ◀ ▶      | A / D, ← →   |
| Jump    | ▲        | W / Space    |
| Punch   | PUNCH    | J            |
| Kick    | KICK     | K            |
| Block   | BLOCK    | L            |
| Special | SPECIAL  | I            |

Add `#demo` to the URL to watch AI vs AI.

## Project structure
```
index.html              ← the game (website entry)
assets/                 ← character sprites, arena, voice
icons/                  ← app icons
manifest.webmanifest    ← makes it installable on phones
sw.js                   ← offline support
source/
  game_template.html    ← game source code (edit this)
  build.ps1             ← builds index.html + assets from source/raw
  serve.ps1             ← local test server (http://localhost:8765)
  raw/                  ← original character images (green background) + reference art
  unity-starter/        ← original Unity C# starter scripts
```

## Edit & rebuild (Windows)
1. Edit `source/game_template.html` or replace images in `source/raw/` (green `#00FF00` background, facing right).
2. Run: `powershell -ExecutionPolicy Bypass -File source\build.ps1`
3. Test: `powershell -ExecutionPolicy Bypass -File source\serve.ps1`, then open http://localhost:8765
