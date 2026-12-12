
<div align="center">

# 🌍 A Forgotten Lost World

**A 2D survival sandbox game featuring exploration, resource gathering, mining, enemies, and equipment.**

[🇷🇺 Русская версия](README.ru.md) | [🇬🇧 English](README.md)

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

---

## 🎮 Download & Play (Windows & Linux)

You don't need to install the game engine to play! Standalone builds for **Windows** and **Linux** are available on the [**Releases**](https://github.com/dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-/releases) page.

### 🪟 Windows (x64)
1. Download and extract `A_Forgotten_Lost_World_v0.6_Windows.zip`.
2. Double-click **`start_windows.bat`** for the quick launch, or run `A_Forgotten_Lost_World.exe`.

### 🐧 Linux (x64)
1. Download and extract `A_Forgotten_Lost_World_v0.6_Linux.zip`.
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

### v0.6 Highlights
- WASD and arrow-key movement with normalized diagonal motion.
- Added player health, enemy damage, a death state, and a fullscreen death screen.
- Added Restart and Main Menu actions after death.
- Added enemy, item, armor, and world-generation features from the master branch.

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
