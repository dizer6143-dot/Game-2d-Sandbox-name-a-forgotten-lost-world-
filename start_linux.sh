#!/usr/bin/env bash
set -euo pipefail

readonly CURRENT_VERSION="v0.5"
readonly REPOSITORY="dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_PATH="$SCRIPT_DIR/$(basename -- "${BASH_SOURCE[0]}")"
readonly ORIGINAL_ARGS=("$@")
GAME_BIN=""
GAME_DIR="$SCRIPT_DIR"

for candidate in \
	"$SCRIPT_DIR/builds/linux/A_Forgotten_Lost_World.x86_64" \
	"$SCRIPT_DIR/linux/A_Forgotten_Lost_World.x86_64" \
	"$SCRIPT_DIR/A_Forgotten_Lost_World.x86_64"; do
	if [[ -f "$candidate" ]]; then
		GAME_BIN="$candidate"
		GAME_DIR="$(dirname -- "$candidate")"
		break
	fi
done

version_is_newer() {
	local candidate="${1#v}"
	local current="${2#v}"
	[[ "$candidate" != "$current" && "$(printf '%s\n' "$current" "$candidate" | sort -V | tail -n 1)" == "$candidate" ]]
}

open_prompt_terminal() {
	local terminal="$1"
	shift
	case "$terminal" in
		x-terminal-emulator) "$terminal" -e env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		gnome-terminal) "$terminal" -- env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		konsole) "$terminal" -e env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		xfce4-terminal) "$terminal" --execute env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		kitty) "$terminal" env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		alacritty) "$terminal" -e env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
		xterm) "$terminal" -e env AFW_TERMINAL_RESTARTED=1 bash "$SCRIPT_PATH" "$@" ;;
	esac
}

ask_yes_no() {
	local question="$1"
	local answer=""
	local terminal

	if [[ -t 0 ]]; then
		read -r -p "$question [д/y]: " answer || true
		[[ "$answer" =~ ^([дДyY])$ ]]
		return
	fi

	if [[ "${AFW_TERMINAL_RESTARTED:-0}" != "1" ]]; then
		for terminal in x-terminal-emulator gnome-terminal konsole xfce4-terminal kitty alacritty xterm; do
			if command -v "$terminal" >/dev/null 2>&1; then
				if open_prompt_terminal "$terminal" "${ORIGINAL_ARGS[@]}" >/dev/null 2>&1 & then
					echo "Открываю терминал для подтверждения..."
					return 2
				fi
			fi
		done
	fi

	if command -v zenity >/dev/null 2>&1; then
		zenity --question --title="A Forgotten Lost World" --text="$question" --ok-label="Да" --cancel-label="Нет" >/dev/null 2>&1
		return
	elif command -v kdialog >/dev/null 2>&1; then
		kdialog --yesno "$question" --title "A Forgotten Lost World" >/dev/null 2>&1
		return
	fi

	echo "Нет доступного терминала или диалогового окна; скачивание отменено."
	return 1
}

confirm_or_exit() {
	local question="$1"
	local result=0
	ask_yes_no "$question" || result=$?
	if [[ "$result" -eq 2 ]]; then
		exit 0
	fi
	[[ "$result" -eq 0 ]]
}

fetch_url() {
	local url="$1"
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL --max-time 20 -H "User-Agent: A-Forgotten-Lost-World" "$url"
	elif command -v wget >/dev/null 2>&1; then
		wget -qO- "$url"
	else
		return 1
	fi
}

get_latest_release() {
	local response
	local parsed
	response="$(fetch_url "https://api.github.com/repos/$REPOSITORY/releases/latest")" || {
		echo "Не удалось проверить обновления; запускаю текущую версию."
		return 1
	}

	if command -v python3 >/dev/null 2>&1; then
		parsed="$(python3 -c 'import json,sys; release=json.load(sys.stdin); asset=next((a for a in release.get("assets",[]) if a.get("name","").startswith("A_Forgotten_Lost_World_v") and a.get("name","").endswith("_Linux.zip")), None); print((release.get("tag_name","") + "\t" + (asset.get("browser_download_url","") if asset else "")))' <<<"$response")"
	elif command -v jq >/dev/null 2>&1; then
		parsed="$(jq -r '[.tag_name, ([.assets[] | select(.name | startswith("A_Forgotten_Lost_World_v") and endswith("_Linux.zip"))][0].browser_download_url // "")] | join("\t")' <<<"$response")"
	else
		echo "Для проверки обновлений нужен jq или Python 3; запускаю текущую версию."
		return 1
	fi

	IFS=$'\t' read -r LATEST_TAG UPDATE_URL <<<"$parsed"
	[[ -n "${LATEST_TAG:-}" && -n "${UPDATE_URL:-}" ]]
}

download_update() {
	local latest_tag="$1"
	local url="$2"
	local archive_dir
	local current_version="$CURRENT_VERSION"
	local version_file="$GAME_DIR/.game-version"

	if [[ -r "$version_file" ]]; then
		read -r current_version <"$version_file" || current_version="$CURRENT_VERSION"
	fi
	if ! version_is_newer "$latest_tag" "$current_version"; then
		return 0
	fi
	if ! command -v unzip >/dev/null 2>&1; then
		echo "Не найден unzip; обновление пропущено, запускаю текущую версию."
		return 1
	fi
	if ! confirm_or_exit "Доступна версия $latest_tag. Скачать и обновить игру?" ; then
		echo "Обновление пропущено; запускаю текущую версию."
		return 1
	fi

	archive_dir="$(mktemp -d)"
	echo "Скачиваю архив обновления..."
	if ! fetch_url "$url" >"$archive_dir/update.zip"; then
		echo "Не удалось скачать обновление; запускаю текущую версию."
		rm -rf -- "$archive_dir"
		return 1
	fi

	if ! unzip -p "$archive_dir/update.zip" A_Forgotten_Lost_World.x86_64 >"$archive_dir/game" 2>/dev/null ||
		[[ ! -s "$archive_dir/game" ]]; then
		echo "В архиве обновления не найден файл игры; запускаю текущую версию."
		rm -rf -- "$archive_dir"
		return 1
	fi

	mkdir -p -- "$GAME_DIR"
	chmod +x "$archive_dir/game"
	mv -f -- "$archive_dir/game" "$GAME_DIR/A_Forgotten_Lost_World.x86_64"
	printf '%s\n' "$latest_tag" >"$version_file"
	GAME_BIN="$GAME_DIR/A_Forgotten_Lost_World.x86_64"
	echo "Игра обновлена до $latest_tag."
	rm -rf -- "$archive_dir"
}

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
			packages=(libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxrender1 libxext6 libxxf86vm1 libxcb1 libxkbcommon0 libgl1 libpulse0 libudev1 libfontconfig1 libfreetype6)
			if command -v apt-cache >/dev/null 2>&1 && apt-cache show libasound2t64 >/dev/null 2>&1; then
				packages+=(libasound2t64)
			else
				packages+=(libasound2)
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
		echo "Не удалось определить поддерживаемый пакетный менеджер."
		echo "Отсутствуют системные библиотеки: $missing"
		return 1
	fi
	if ! confirm_or_exit "Не найдены системные библиотеки: $missing. Скачать и установить нужные библиотеки через $package_manager?" ; then
		echo "Установка отменена; запускаю текущую версию игры."
		return 1
	fi

	run_privileged() {
		if [[ "$EUID" -eq 0 ]]; then
			"$@"
		elif [[ -t 0 ]] && command -v sudo >/dev/null 2>&1; then
			sudo "$@"
		elif command -v pkexec >/dev/null 2>&1; then
			pkexec "$@"
		elif [[ -n "${SUDO_ASKPASS:-}" ]] && command -v sudo >/dev/null 2>&1; then
			sudo -A "$@"
		else
			echo "Не найден способ получить права администратора; запускаю текущую версию."
			return 1
		fi
	}

	case "$package_manager" in
		apt)
			run_privileged apt-get update && run_privileged apt-get install -y "${packages[@]}"
			;;
		pacman)
			run_privileged pacman -Sy --needed --noconfirm "${packages[@]}"
			;;
		dnf)
			run_privileged dnf install -y "${packages[@]}"
			;;
		zypper)
			run_privileged zypper --non-interactive install "${packages[@]}"
			;;
	esac
}

if get_latest_release; then
	current_version="$CURRENT_VERSION"
	if [[ -r "$GAME_DIR/.game-version" ]]; then
		read -r current_version <"$GAME_DIR/.game-version" || current_version="$CURRENT_VERSION"
	fi
	if version_is_newer "$LATEST_TAG" "$current_version"; then
		download_update "$LATEST_TAG" "$UPDATE_URL" || true
	fi
fi

if [[ -n "$GAME_BIN" && -f "$GAME_BIN" ]] && command -v ldd >/dev/null 2>&1; then
	missing_libraries="$(ldd "$GAME_BIN" 2>/dev/null | awk '/not found/ { print $1 }' | sort -u | tr '\n' ' ')"
	if [[ -n "$missing_libraries" ]]; then
		install_runtime_libraries "$missing_libraries" || true
	fi
fi

if [[ -n "$GAME_BIN" && -f "$GAME_BIN" ]]; then
	if [[ ! -x "$GAME_BIN" ]]; then
		chmod +x "$GAME_BIN"
	fi
	echo "Запускаю игру для Linux..."
	exec "$GAME_BIN" "$@"
fi

if command -v godot4 >/dev/null 2>&1; then
	echo "Запускаю проект через Godot 4..."
	exec godot4 --path "$SCRIPT_DIR" "$@"
elif command -v godot >/dev/null 2>&1; then
	echo "Запускаю проект через Godot..."
	exec godot --path "$SCRIPT_DIR" "$@"
fi

echo "ОШИБКА: Не найдена готовая Linux-сборка и не установлен Godot 4."
echo "Распакуйте сборку рядом со скриптом или установите Godot 4."
exit 1
