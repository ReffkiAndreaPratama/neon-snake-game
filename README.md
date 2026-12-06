# Neon Snake

A neon-themed fruit snake arcade game: eat as much fruit as you can - the snake
grows longer and faster - and never hit the wall or your own body. Made with
Godot 4.7, targeting HTML5 so it can be played on a phone browser.

![Gameplay](docs/screenshot-gameplay.png)

**Play in the browser:** https://reffkiandreapratama.github.io/neon-snake-game/

Bahasa Indonesia: [README.id.md](README.id.md)

## Features

- 14x20 grid on a neon board with a glow frame.
- 8 fruit types (CC0 assets) with a pulsing animation.
- Gradient neon snake (cyan head -> purple tail) complete with eyes.
- Speed increases with every fruit eaten.
- Score + best score saved (`user://neon_snake.cfg`).
- Swipe controls (phone) and arrow keys / WASD (desktop).
- Juice effects: eat particles, score popups, screen shake on game over.
- Title screen, game over screen, NEW BEST banner.
- Procedural SFX & music (no audio files), mute toggle (persisted).
- Demo mode (`--demo`) with a BFS pathfinding bot for automated testing.
- Vertical 480x800 portrait layout.

## Controls

| Action | Control |
| --- | --- |
| Turn | Swipe / arrows / WASD |
| Start / restart | Tap or `Space` |
| Mute | Speaker icon or `M` |

## Running

1. Open Godot 4.7, choose **Import**, then select `neon-snake/project.godot`.
2. Press **F5**.

### Demo mode (optional)

```powershell
godot --path neon-snake -- --demo   # bot plays automatically
```

## Project structure

```
neon-snake/
├─ project.godot
├─ icon.svg
├─ scenes/main.tscn
├─ assets/fruits/      # CC0 fruit icons (see Credits)
└─ scripts/
   ├─ main.gd           # grid, snake, input, demo bot, rendering
   ├─ hud.gd            # score, best, title screen, game over
   └─ sfx.gd            # procedural SFX & music
```

## Asset credits

- **Pixel fruit pack** - fruit icons, **CC0** license, from OpenGameArt.
- Source details are in `assets/fruits/LICENSE.txt`.
- Snake, board, HUD and effects are drawn in code with a neon palette.
- SFX are synthesized procedurally; the font is Godot's built-in font.

## Web build (HTML5)

The Godot 4.7.2 export templates must be installed
(`%APPDATA%\Godot\export_templates\4.7.2.stable\`). Then:

1. In the editor: **Project > Export > Web**, export to `build/web`.
2. Zip the **contents** of `build/web`, upload to itch.io as *Kind of project: HTML*
   with a `480 x 800` embed.

Or from the CLI:

```powershell
godot --headless --path neon-snake --export-release "Web" "build/web/index.html"
```
