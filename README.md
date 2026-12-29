
<div align="center">

# 🌍 A Forgotten Lost World

**A 2D survival sandbox game featuring exploration, resource gathering, mining, enemies, and equipment.**

[🇺🇸/🇬🇧 English](README.md) | [🇫🇷 Français](README.fr.md) | [🇷🇺 Русский язык](README.ru.md)

</div>

---

## 📖 About the Game

**A Forgotten Lost World** is an independent 2D sandbox game developed with the **Godot Engine**. Dive into an unknown world where you must gather resources, mine valuable ores, craft gear, and survive against dangerous enemies and bosses.

> *Note: The game is currently under active development.*

---

## ✨ Key Features

- 🧱 **2D Sandbox Gameplay** — Build, dig, and shape the world around you.
- ❤️ **Survival Mechanics** — Manage your health and prepare for hazards.
- 🗺️ **World Exploration** — Discover diverse biomes and hidden areas.
- ⛏️ **Mining & Resource Gathering** — Collect wood, stone, copper, iron, and gold.
- ⚔️ **Combat & Equipment** — Use weapons and armor while surviving enemy encounters.
- 🌲 **Expanded Sandbox World** — Explore forest and cave areas, gather resources, open treasure chests, and place or remove blocks.
- 🌐 **Three Interface Languages** — Switch between English, Russian, and French from the main menu.
- ☠️ **Complete Death Flow** — A one-shot death animation, falling-out-of-world detection, and a localized death screen.

---

## 🎮 Download & Play (Windows & Linux)

You don't need to install the game engine to play! Standalone builds for **Windows** and **Linux** are available on the [**Releases**](https://github.com/dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-/releases) page.

### 🪟 Windows (x64)
1. Download and extract `A_Forgotten_Lost_World_v0.8.1_Windows.zip`.
2. Double-click **`start_windows.bat`** for the quick launch, or run `A_Forgotten_Lost_World.exe`.

### 🐧 Linux (x64)
1. Download and extract `A_Forgotten_Lost_World_v0.8.1_Linux.zip`.
2. Open a terminal in the extracted folder and launch:
   ```bash
   chmod +x start_linux.sh
   ./start_linux.sh
   ```
   The launcher starts the bundled game. It checks GitHub Releases for updates and asks before downloading; it also asks before installing missing system libraries.

The new transparent logo is embedded in the game and used as its icon. In fullscreen, the canvas-items layout adapts to the display resolution. Windows may offer the official Visual C++ Runtime installer if `vcruntime140.dll` is missing.

### Controls
- **A / D** or **Left / Right arrows** - Move left and right
- **W / Up arrow** - Move up and jump
- **S / Down arrow** - Move down and fast-fall
- **Space** - Jump
- **E** - Open or close inventory
- **Left mouse button** - Attack
- **Right mouse button** - Place a block near the player
- **Q** - Mine a nearby block
- Falling below the lower world boundary causes death.

When health reaches zero or the character falls beyond the world boundary, the character plays a one-time death animation before the `YOU DIED` screen appears. The world can then be restarted or the main menu can be opened.

---

## 🛠️ Running from Source

### Requirements
- **Godot Engine 4.7** (or a compatible 4.x version).

### Setup & Launch
1. Clone the repository:
   ```bash
   git clone https://github.com/dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-.git
   cd Game-2d-Sandbox-name-a-forgotten-lost-world-
   ```
2. Open the project in the **Godot Editor** by importing `project.godot`, or launch it directly from the terminal:
   ```bash
   godot --path .
   ```

For a quick source-project launch, use `start_windows.bat` on Windows or `./start_linux.sh` on Linux. If no exported game is present, the launchers use Godot 4 from your `PATH`. The Linux launcher can offer to install missing graphics/audio runtime libraries using apt, pacman, dnf, or zypper. This Godot project has no Python or pip dependencies.

For local splash-screen artwork, create a `splash_screen/` folder in the project root. Git ignores this folder, and its contents are not included in release builds.

### v0.8.1 Highlights
- Added confirmation before deleting a saved world.
- Updated Linux and Windows release builds.

### v0.8 Highlights
- Added seeded procedural terrain generation with generated plants and trees.
- Positioned the player, enemies, and treasure chests above the generated surface.
- Added a saved-world browser and a form to create worlds with optional seeds.
- Added confirmed world deletion from the saved-world list.
- Added autosaving and an Escape pause menu with save-and-return-to-menu.

### v0.7 Highlights
- Restored the exact static world map, terrain, tile layout, surfaces and player start from v0.6.
- Added forest/cave enemy variants, treasure chests and underground landmarks without replacing the v0.6 map.
- Added localized first-launch tutorial with skip and repeat-tutorial controls.
- Added 1920×1080 and 2560×1440 resolution choices, window modes and interface scaling.
- Restored and enlarged the original full-screen ASCII death art.
- Added a one-shot character death animation and falling-out-of-world detection.
- Added forest/cave enemy variants, treasure chests, and underground landmarks.
- Added block mining and placement controls.
- Added English, Russian, and French interface selection.
- Reworked the main menu and death screen with centered containers and ultrawide-safe layouts.
- Added localized ASCII character speech for English, Russian, and French.
- ASCII speech uses the original line width and does not alter the decorative ASCII geometry.

---

## 🤝 Contributing

Contributions, bug reports, and feature suggestions are always welcome! Please open an issue or discuss significant changes with the project maintainer before submitting a Pull Request.

---

## 👥 Authors & Credits

- **DIZER** — Original game developer and project creator.
- **Miryo Bun** — Cross-platform builds (Linux/Windows), repository maintenance, and documentation.

---

## 📄 License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.
See the [`LICENSE`](LICENSE) file for the full license text.
