#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
GAME_BIN=""

for candidate in \
	"$PROJECT_DIR/builds/linux/A_Forgotten_Lost_World.x86_64" \
	"$PROJECT_DIR/linux/A_Forgotten_Lost_World.x86_64" \
	"$PROJECT_DIR/A_Forgotten_Lost_World.x86_64"; do
	if [[ -f "$candidate" ]]; then
		GAME_BIN="$candidate"
		break
	fi
done

install_runtime_libraries() {
	local missing="$1"
	local distro_id=""
	local package_manager=""
	local -a packages=()

	if [[ -r /etc/os-release ]]; then
		distro_id="$(. /etc/os-release; printf '%s' "${ID:-}")"
	fi

	case "$distro_id" in
		debian|ubuntu|linuxmint|pop)
			package_manager="apt"
			packages=(libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxrender1 libxext6 libxxf86vm1 libxcb1 libxkbcommon0 libgl1 libasound2 libpulse0 libudev1 libfontconfig1 libfreetype6)
			if apt-cache show libasound2t64 >/dev/null 2>&1; then
				packages+=(libasound2t64)
			fi
			;;
		arch|manjaro|endeavouros)
			package_manager="pacman"
			packages=(libx11 libxcursor libxinerama libxi libxrandr libxrender libxext libxxf86vm libxcb libxkbcommon libglvnd alsa-lib libpulse systemd-libs fontconfig freetype2)
			;;
		fedora|rhel|centos)
			package_manager="dnf"
			packages=(libX11 libXcursor libXinerama libXi libXrandr libXrender libXext libXxf86vm libxcb libxkbcommon mesa-libGL alsa-lib pulseaudio-libs systemd-libs fontconfig freetype)
			;;
		opensuse*|sles)
			package_manager="zypper"
			packages=(libX11-6 libXcursor1 libXinerama1 libXi6 libXrandr2 libXrender1 libXext6 libXxf86vm1 libxcb1 libxkbcommon0 Mesa-libGL1 alsa libpulse0 libudev1 fontconfig freetype2)
			;;
	esac

	if [[ -z "$package_manager" ]]; then
		if command -v apt-get >/dev/null 2>&1; then
			package_manager="apt"
			packages=(libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxrender1 libxext6 libxxf86vm1 libxcb1 libxkbcommon0 libgl1 libasound2 libpulse0 libudev1 libfontconfig1 libfreetype6)
		elif command -v pacman >/dev/null 2>&1; then
			package_manager="pacman"
			packages=(libx11 libxcursor libxinerama libxi libxrandr libxrender libxext libxxf86vm libxcb libxkbcommon libglvnd alsa-lib libpulse systemd-libs fontconfig freetype2)
		elif command -v dnf >/dev/null 2>&1; then
			package_manager="dnf"
			packages=(libX11 libXcursor libXinerama libXi libXrandr libXrender libXext libXxf86vm libxcb libxkbcommon mesa-libGL alsa-lib pulseaudio-libs systemd-libs fontconfig freetype)
		elif command -v zypper >/dev/null 2>&1; then
			package_manager="zypper"
			packages=(libX11-6 libXcursor1 libXinerama1 libXi6 libXrandr2 libXrender1 libXext6 libXxf86vm1 libxcb1 libxkbcommon0 Mesa-libGL1 alsa libpulse0 libudev1 fontconfig freetype2)
		fi
	fi

	if [[ -z "$package_manager" ]]; then
		echo "Не удалось определить поддерживаемый пакетный менеджер."
		echo "Отсутствуют системные библиотеки: $missing"
		return 1
	fi

	echo "Для запуска не хватает системных библиотек: $missing"
	echo "Потребуется установить стандартные библиотеки графики и звука через $package_manager."
	read -r -p "Продолжить установку? [д/Н] " answer
	if [[ ! "$answer" =~ ^([дДyY])$ ]]; then
		echo "Установка отменена."
		return 1
	fi

	if [[ "$EUID" -eq 0 ]]; then
		SUDO=()
	elif command -v sudo >/dev/null 2>&1; then
		SUDO=(sudo)
		"${SUDO[@]}" -v
	else
		echo "Для установки библиотек нужны права администратора (sudo)."
		return 1
	fi

	case "$package_manager" in
		apt)
			"${SUDO[@]}" apt-get update
			"${SUDO[@]}" apt-get install -y "${packages[@]}"
			;;
		pacman)
			"${SUDO[@]}" pacman -Sy --needed --noconfirm "${packages[@]}"
			;;
		dnf)
			"${SUDO[@]}" dnf install -y "${packages[@]}"
			;;
		zypper)
			"${SUDO[@]}" zypper --non-interactive install "${packages[@]}"
			;;
	esac
}

if [[ -n "$GAME_BIN" ]]; then
	chmod +x "$GAME_BIN"
	if command -v ldd >/dev/null 2>&1; then
		missing_libraries="$(ldd "$GAME_BIN" 2>/dev/null | awk '/not found/ { print $1 }' | sort -u | tr '\n' ' ')"
		if [[ -n "$missing_libraries" ]]; then
			install_runtime_libraries "$missing_libraries"
		fi
	fi
	echo "Запускаю готовую игру для Linux..."
	exec "$GAME_BIN" "$@"
fi

if command -v godot4 >/dev/null 2>&1; then
	echo "Запускаю проект через Godot 4..."
	exec godot4 --path "$PROJECT_DIR" "$@"
elif command -v godot >/dev/null 2>&1; then
	echo "Запускаю проект через Godot..."
	exec godot --path "$PROJECT_DIR" "$@"
fi

echo "ОШИБКА: Не найдена готовая Linux-сборка и не установлен Godot 4."
echo "Распакуйте сборку в builds/linux/ или установите Godot 4 и запустите скрипт повторно."
exit 1
