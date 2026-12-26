<p align="center">
  <img src="assets/ui/title_logo.png" alt="Man May Cry" width="520">
</p>

# Man May Cry

A fixed-camera 3D boss-rush game built in **Godot 4.7** about a man who refused to cry — fighting through six rooms, each holding a demon born from the pain that should have broken him. At the end of the sixth room, there is no victory — only **Peace**.

## Features

- **Custom retro title screen** with `Start` and `Continue` (saves progress to `user://save.cfg`).
- **Manual-advance animated story intro** (4 beats) introducing the story and both shots.
- **Six distinct bosses**, each with its own room props, lighting, and behavior:
  1. **I. Greed** — warm gold hoard, lunge attack
  2. **II. Pride** — crimson/amber banners, heavy armored lunge
  3. **III. Anger** — harsh red arena, fast aggressive charge
  4. **IV. Delusion** — misty violet chamber, ranged orb volleys
  5. **V. Suspicion** — cold teal shadows, quick dash-lunge
  6. **VI. Karma** — stark silver mirror chamber, alternating ranged and lunge attacks
- **Awareness progression**: defeating each demon collapses it into a glowing **Awareness** orb. Walk into it to absorb it, permanently increasing your damage (`+0.25x`) and restoring `+1` HP.
- **Animated Peace ending** (4 manual beats): meet Peace at the open gate and sit together in the quiet that remains.

## Controls

| Action | Input |
|---|---|
| Move | `WASD` or Arrow Keys |
| Aim | Mouse Cursor |
| **Differentiate** (fast, light shot) | Left-Click |
| **Integrate** (slow, heavy shot) | Right-Click |
| Dodge (with brief invulnerability) | `Space` |
| Advance Story / Skip | `Enter` / `Space` / Click **Next** or **Skip** |
| Restart Current Room | `R` |

## Running Locally

1. Install **Godot 4.7** (standard build).
2. Clone or download this repository.
3. Open `project.godot` in Godot and press **F5** (Play).

## Exporting (Linux)

An `export_presets.cfg` is already included for **Linux `x86_64`**.

1. In Godot, open **Editor → Manage Export Templates… → Download and Install**.
2. Open **Project → Export…** and export the **Linux** preset to `build/linux/man-may-cry.x86_64`.

## Credits

- **Characters (Skeletons):** [KayKit Character Pack: Skeletons](https://github.com/KayKit-Game-Assets/KayKit-Character-Pack-Skeletons-1.0) — CC0
- **Environment & Human/Orc Characters:** [Kenney Mini Dungeon](https://kenney.nl/assets/mini-dungeon) — CC0
- **Engine:** [Godot Engine 4.7](https://godotengine.org/)

## License

Code in this repository is released under the [MIT License](LICENSE). Third-party 3D assets remain under their respective CC0 licenses.
