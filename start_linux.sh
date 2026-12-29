#!/usr/bin/env bash
set -euo pipefail

readonly CURRENT_VERSION="v0.8.1"
readonly REPOSITORY="dizer6143-dot/Game-2d-Sandbox-name-a-forgotten-lost-world-"
readonly SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_PATH="$SCRIPT_DIR/$(basename -- "${BASH_SOURCE[0]}")"
readonly ORIGINAL_ARGS=("$@")
readonly GAME_BIN_NAME="A_Forgotten_Lost_World.x86_64"
# Папка, куда скачивается игра, если рядом со скриптом её нет
readonly DOWNLOAD_DIR="$SCRIPT_DIR/game"
GAME_ROOT="$SCRIPT_DIR"
GAME_BIN=""
GAME_DIR="$SCRIPT_DIR"
GODOT_BIN=""
LDD_TARGET=""
readonly GODOT_LOCAL_DIR="$SCRIPT_DIR/.godot-engine"
LATEST_TAG=""
UPDATE_URL=""

# Ищет готовую сборку рядом со скриптом и в скачанной папке game/
find_game_bin() {
	local root candidate
	for root in "$SCRIPT_DIR" "$DOWNLOAD_DIR"; do
		for candidate in \
			"$root/builds/linux/$GAME_BIN_NAME" \
			"$root/linux/$GAME_BIN_NAME" \
			"$root/$GAME_BIN_NAME"; do
			if [[ -f "$candidate" ]]; then
				GAME_BIN="$candidate"
				GAME_DIR="$(dirname -- "$candidate")"
				return 0
			fi
		done
	done
	return 1
}

# Определяет, где лежит исходный проект Godot (project.godot)
find_project_root() {
	local root
	for root in "$SCRIPT_DIR" "$DOWNLOAD_DIR"; do
		if [[ -f "$root/project.godot" ]]; then
			GAME_ROOT="$root"
			return 0
		fi
	done
	return 1
}

find_game_bin || true

# ---------------------------------------------------------------- утилиты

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

	echo "Нет доступного терминала или диалогового окна; действие отменено."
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

run_privileged() {
	if [[ "$EUID" -eq 0 ]]; then
		"$@"
	elif [[ -t 0 ]] && command -v sudo >/dev/null 2>&1; then
		sudo "$@"
	elif command -v pkexec >/dev/null 2>&1; then
		pkexec "$@"
	elif command -v doas >/dev/null 2>&1 && [[ -t 0 ]]; then
		doas "$@"
	elif [[ -n "${SUDO_ASKPASS:-}" ]] && command -v sudo >/dev/null 2>&1; then
		sudo -A "$@"
	else
		echo "Не найден способ получить права администратора."
		return 1
	fi
}

fetch_url() {
	local url="$1"
	if command -v curl >/dev/null 2>&1; then
		curl -fsSL --max-time 300 -H "User-Agent: A-Forgotten-Lost-World" "$url"
	elif command -v wget >/dev/null 2>&1; then
		wget -qO- --timeout=300 --user-agent="A-Forgotten-Lost-World" "$url"
	else
		return 1
	fi
}

have_downloader() {
	command -v curl >/dev/null 2>&1 || command -v wget >/dev/null 2>&1
}

have_extractor() {
	command -v unzip >/dev/null 2>&1 \
		|| command -v bsdtar >/dev/null 2>&1 \
		|| command -v 7z >/dev/null 2>&1 \
		|| command -v python3 >/dev/null 2>&1
}

extract_zip() {
	local archive="$1"
	local dest="$2"
	mkdir -p -- "$dest"
	if command -v unzip >/dev/null 2>&1; then
		unzip -q -o "$archive" -d "$dest"
	elif command -v bsdtar >/dev/null 2>&1; then
		bsdtar -xf "$archive" -C "$dest"
	elif command -v 7z >/dev/null 2>&1; then
		7z x -y -o"$dest" "$archive" >/dev/null
	elif command -v python3 >/dev/null 2>&1; then
		python3 -c 'import sys,zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$archive" "$dest"
	else
		return 1
	fi
}

# ---------------------------------------------------------------- пакетные менеджеры

detect_package_manager() {
	local pm
	for pm in apt-get pacman dnf zypper xbps-install emerge yum; do
		if command -v "$pm" >/dev/null 2>&1; then
			printf '%s' "$pm"
			return 0
		fi
	done
	return 1
}

# Заполняет массивы TOOL_PACKAGES (curl, unzip) и LIB_PACKAGES (библиотеки игры)
fill_package_lists() {
	local pm="$1"
	TOOL_PACKAGES=()
	LIB_PACKAGES=()
	case "$pm" in
		apt-get)
			TOOL_PACKAGES=(curl unzip ca-certificates)
			LIB_PACKAGES=(libx11-6 libxcursor1 libxinerama1 libxi6 libxrandr2 libxrender1 libxext6 libxxf86vm1 libxcb1 libxkbcommon0 libgl1 libegl1 libpulse0 libudev1 libfontconfig1 libfreetype6 libvulkan1 mesa-vulkan-drivers)
			if command -v apt-cache >/dev/null 2>&1 && apt-cache show libasound2t64 >/dev/null 2>&1; then
				LIB_PACKAGES+=(libasound2t64)
			else
				LIB_PACKAGES+=(libasound2)
			fi
			;;
		pacman)
			TOOL_PACKAGES=(curl unzip ca-certificates)
			LIB_PACKAGES=(libx11 libxcursor libxinerama libxi libxrandr libxrender libxext libxxf86vm libxcb libxkbcommon libglvnd alsa-lib libpulse systemd-libs fontconfig freetype2 vulkan-icd-loader mesa)
			;;
		dnf|yum)
			TOOL_PACKAGES=(curl unzip ca-certificates)
			LIB_PACKAGES=(libX11 libXcursor libXinerama libXi libXrandr libXrender libXext libXxf86vm libxcb libxkbcommon mesa-libGL mesa-libEGL alsa-lib pulseaudio-libs systemd-libs fontconfig freetype vulkan-loader mesa-vulkan-drivers)
			;;
		zypper)
			TOOL_PACKAGES=(curl unzip ca-certificates)
			LIB_PACKAGES=(libX11-6 libXcursor1 libXinerama1 libXi6 libXrandr2 libXrender1 libXext6 libXxf86vm1 libxcb1 libxkbcommon0 Mesa-libGL1 Mesa-libEGL1 libasound2 libpulse0 libudev1 fontconfig libfreetype6 libvulkan1)
			;;
		xbps-install)
			TOOL_PACKAGES=(curl unzip ca-certificates)
			LIB_PACKAGES=(libX11 libXcursor libXinerama libXi libXrandr libXrender libXext libXxf86vm libxcb libxkbcommon libglvnd alsa-lib libpulseaudio eudev fontconfig freetype vulkan-loader mesa-dri)
			;;
		emerge)
			TOOL_PACKAGES=(net-misc/curl app-arch/unzip)
			LIB_PACKAGES=(x11-libs/libX11 x11-libs/libXcursor x11-libs/libXinerama x11-libs/libXi x11-libs/libXrandr x11-libs/libXrender x11-libs/libXext x11-libs/libXxf86vm x11-libs/libxcb x11-libs/libxkbcommon media-libs/libglvnd media-libs/alsa-lib media-libs/libpulse virtual/libudev media-libs/fontconfig media-libs/freetype media-libs/vulkan-loader)
			;;
	esac
}

pm_install_cmd() {
	local pm="$1"
	shift
	case "$pm" in
		apt-get) run_privileged env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@" ;;
		pacman) run_privileged pacman -S --needed --noconfirm "$@" ;;
		dnf) run_privileged dnf install -y "$@" ;;
		yum) run_privileged yum install -y "$@" ;;
		zypper) run_privileged zypper --non-interactive install "$@" ;;
		xbps-install) run_privileged xbps-install -Sy "$@" ;;
		emerge) run_privileged emerge --noreplace --quiet "$@" ;;
	esac
}

# Сначала пробуем поставить всё разом; если не вышло — по одному пакету,
# чтобы одно устаревшее/отсутствующее имя не ломало установку остальных.
install_package_list() {
	local pm="$1"
	shift
	local -a list=("$@")
	local pkg

	if [[ "$pm" == "apt-get" ]]; then
		run_privileged apt-get update || true
	fi
	if pm_install_cmd "$pm" "${list[@]}"; then
		return 0
	fi
	echo "Пакетная установка целиком не удалась; ставлю по одному пакету..."
	for pkg in "${list[@]}"; do
		pm_install_cmd "$pm" "$pkg" >/dev/null 2>&1 || echo "  пропущен: $pkg"
	done
	return 0
}

is_nixos() {
	[[ -e /etc/NIXOS ]] || grep -qi '^ID=nixos' /etc/os-release 2>/dev/null
}

# Ставит curl/unzip, если их нет
ensure_basic_tools() {
	local pm

	if have_downloader && have_extractor; then
		return 0
	fi
	if ! pm="$(detect_package_manager)"; then
		echo "Нужны curl (или wget) и unzip, но поддерживаемый пакетный менеджер не найден."
		echo "Установите их вручную и запустите скрипт снова."
		return 1
	fi
	fill_package_lists "$pm"
	if ! confirm_or_exit "Не хватает curl/unzip. Установить через $pm?"; then
		echo "Установка отменена."
		return 1
	fi
	install_package_list "$pm" "${TOOL_PACKAGES[@]}"
	have_downloader && have_extractor
}

# Возвращает список отсутствующих библиотек (через ldd и ldconfig)
find_missing_libraries() {
	local -a missing=()
	local lib
	local ldconfig_cache=""

	if [[ -n "${LDD_TARGET:-}" && -f "$LDD_TARGET" ]] && command -v ldd >/dev/null 2>&1; then
		while IFS= read -r lib; do
			if [[ -n "$lib" ]]; then missing+=("$lib"); fi
		done < <(ldd "$LDD_TARGET" 2>/dev/null | awk '/not found/ { print $1 }' | sort -u)
	fi

	# Эти библиотеки Godot подгружает через dlopen, ldd их не показывает
	if command -v ldconfig >/dev/null 2>&1 || [[ -x /sbin/ldconfig ]]; then
		ldconfig_cache="$( (ldconfig -p 2>/dev/null || /sbin/ldconfig -p 2>/dev/null) || true)"
	fi
	if [[ -n "$ldconfig_cache" ]]; then
		for lib in libX11.so.6 libXcursor.so.1 libXinerama.so.1 libXi.so.6 libXrandr.so.2 libxkbcommon.so.0 libGL.so.1 libasound.so.2 libpulse.so.0 libudev.so.1 libfontconfig.so.1; do
			if ! grep -q "$lib" <<<"$ldconfig_cache"; then
				missing+=("$lib")
			fi
		done
	fi

	printf '%s ' "${missing[@]:-}" | tr -s ' ' | sed 's/^ *//; s/ *$//'
}

install_runtime_libraries() {
	local missing="$1"
	local pm

	if is_nixos; then
		echo "Обнаружена NixOS: пакеты ставятся иначе."
		echo "Не хватает: $missing"
		echo "Включите programs.nix-ld.enable = true или запустите игру так: steam-run $GAME_BIN"
		return 1
	fi
	if ! pm="$(detect_package_manager)"; then
		echo "Не удалось определить поддерживаемый пакетный менеджер."
		echo "Отсутствуют системные библиотеки: $missing"
		echo "Поддерживаются: apt (Debian/Ubuntu/Mint), pacman (Arch/Manjaro), dnf/yum (Fedora/RHEL), zypper (openSUSE), xbps (Void), emerge (Gentoo)."
		return 1
	fi
	fill_package_lists "$pm"
	if ! confirm_or_exit "Не найдены системные библиотеки: $missing. Скачать и установить нужные библиотеки через $pm?"; then
		echo "Установка отменена; запускаю игру как есть."
		return 1
	fi
	install_package_list "$pm" "${LIB_PACKAGES[@]}"
}

# ---------------------------------------------------------------- релизы

get_latest_release() {
	local response
	local parsed

	if ! have_downloader; then
		echo "Нет curl или wget — не могу проверить обновления."
		return 1
	fi
	response="$(fetch_url "https://api.github.com/repos/$REPOSITORY/releases/latest")" || {
		echo "Не удалось проверить обновления (нет сети или лимит GitHub)."
		return 1
	}

	if command -v python3 >/dev/null 2>&1; then
		parsed="$(python3 -c 'import json,sys; release=json.load(sys.stdin); asset=next((a for a in release.get("assets",[]) if a.get("name","").startswith("A_Forgotten_Lost_World_v") and a.get("name","").endswith("_Linux.zip")), None); print((release.get("tag_name","") + "\t" + (asset.get("browser_download_url","") if asset else "")))' <<<"$response")"
	elif command -v jq >/dev/null 2>&1; then
		parsed="$(jq -r '[.tag_name, ([.assets[] | select(.name | startswith("A_Forgotten_Lost_World_v") and endswith("_Linux.zip"))][0].browser_download_url // "")] | join("\t")' <<<"$response")"
	else
		# Запасной вариант без python/jq
		local tag url
		tag="$(grep -o '"tag_name"[[:space:]]*:[[:space:]]*"[^"]*"' <<<"$response" | head -n1 | sed 's/.*"\([^"]*\)"$/\1/')"
		url="$(grep -o '"browser_download_url"[[:space:]]*:[[:space:]]*"[^"]*_Linux\.zip"' <<<"$response" | head -n1 | sed 's/.*"\([^"]*\)"$/\1/')"
		parsed="$tag"$'\t'"$url"
	fi

	IFS=$'\t' read -r LATEST_TAG UPDATE_URL <<<"$parsed"
	[[ -n "${LATEST_TAG:-}" && -n "${UPDATE_URL:-}" ]]
}

# Скачивает и ставит релиз. Работает и для первой установки, и для обновления.
install_release() {
	local tag="$1"
	local url="$2"
	local target_dir="$3"
	local work_dir
	local found_bin
	local src_dir

	work_dir="$(mktemp -d)"
	echo "Скачиваю игру $tag..."
	if ! fetch_url "$url" >"$work_dir/update.zip"; then
		echo "Не удалось скачать архив."
		rm -rf -- "$work_dir"
		return 1
	fi
	if ! extract_zip "$work_dir/update.zip" "$work_dir/unpacked"; then
		echo "Не удалось распаковать архив."
		rm -rf -- "$work_dir"
		return 1
	fi

	found_bin="$(find "$work_dir/unpacked" -type f -name "$GAME_BIN_NAME" | head -n 1)"
	if [[ -z "$found_bin" ]]; then
		echo "В архиве не найден файл игры."
		rm -rf -- "$work_dir"
		return 1
	fi
	src_dir="$(dirname -- "$found_bin")"

	mkdir -p -- "$target_dir"
	cp -rf -- "$src_dir"/. "$target_dir"/
	chmod +x "$target_dir/$GAME_BIN_NAME"
	printf '%s\n' "$tag" >"$target_dir/.game-version"

	GAME_DIR="$target_dir"
	GAME_BIN="$target_dir/$GAME_BIN_NAME"
	rm -rf -- "$work_dir"
	echo "Игра установлена: $tag"
}

# ---------------------------------------------------------------- исходный архив

# Скачивает zip-архив репозитория (ветка main или master) в папку game/
download_source_archive() {
	local branch work_dir proj
	work_dir="$(mktemp -d)"
	for branch in main master; do
		echo "Скачиваю архив игры с GitHub (ветка $branch)..."
		if fetch_url "https://github.com/$REPOSITORY/archive/refs/heads/$branch.zip" >"$work_dir/src.zip" 2>/dev/null \
			&& extract_zip "$work_dir/src.zip" "$work_dir/unpacked" 2>/dev/null; then
			proj="$(find "$work_dir/unpacked" -maxdepth 3 -type f -name project.godot | head -n 1)"
			if [[ -n "$proj" ]]; then
				mkdir -p -- "$DOWNLOAD_DIR"
				cp -rf -- "$(dirname -- "$proj")"/. "$DOWNLOAD_DIR"/
				rm -rf -- "$work_dir"
				GAME_ROOT="$DOWNLOAD_DIR"
				echo "Игра скачана в $DOWNLOAD_DIR"
				return 0
			fi
		fi
		rm -rf -- "$work_dir/unpacked" "$work_dir/src.zip"
	done
	echo "Не удалось скачать архив игры (нет сети или в репозитории нет project.godot)."
	rm -rf -- "$work_dir"
	return 1
}

# ---------------------------------------------------------------- Godot

find_godot() {
	local candidate
	GODOT_BIN=""
	if command -v godot4 >/dev/null 2>&1; then
		GODOT_BIN="$(command -v godot4)"
	elif command -v godot >/dev/null 2>&1; then
		GODOT_BIN="$(command -v godot)"
	else
		candidate="$(find "$GODOT_LOCAL_DIR" -maxdepth 2 -type f -name 'Godot_v*linux*' ! -name '*.zip' 2>/dev/null | head -n 1 || true)"
		if [[ -n "$candidate" ]]; then
			GODOT_BIN="$candidate"
		fi
	fi
}

# Скачивает Godot нужной версии (по project.godot) в .godot-engine
install_godot() {
	local ver=""
	local tag=""
	local suffix=""
	local url
	local work_dir
	local found

	case "$(uname -m)" in
		x86_64|amd64) suffix="linux.x86_64" ;;
		aarch64|arm64) suffix="linux.arm64" ;;
		i386|i686) suffix="linux.x86_32" ;;
		*) echo "Неподдерживаемая архитектура: $(uname -m)"; return 1 ;;
	esac

	ver="$(grep -o 'PackedStringArray("[0-9]*\.[0-9]*' "$GAME_ROOT/project.godot" 2>/dev/null | head -n 1 | sed 's/.*("//')" || true
	if [[ -n "$ver" ]]; then
		tag="${ver}-stable"
	elif response="$(fetch_url "https://api.github.com/repos/godotengine/godot/releases/latest")"; then
		tag="$(grep -o '"tag_name"[[:space:]]*:[[:space:]]*"[^"]*"' <<<"$response" | head -n 1 | sed 's/.*"\([^"]*\)"$/\1/')" || true
	fi
	if [[ -z "$tag" ]]; then
		echo "Не удалось определить версию Godot."
		return 1
	fi

	if ! confirm_or_exit "Godot не найден. Скачать Godot $tag (около 60 МБ) и использовать для запуска проекта?"; then
		echo "Скачивание Godot отменено."
		return 1
	fi

	url="https://github.com/godotengine/godot/releases/download/${tag}/Godot_v${tag}_${suffix}.zip"
	work_dir="$(mktemp -d)"
	echo "Скачиваю Godot $tag..."
	if ! fetch_url "$url" >"$work_dir/godot.zip"; then
		echo "Не удалось скачать Godot: $url"
		rm -rf -- "$work_dir"
		return 1
	fi
	if ! extract_zip "$work_dir/godot.zip" "$work_dir/unpacked"; then
		echo "Не удалось распаковать Godot."
		rm -rf -- "$work_dir"
		return 1
	fi
	found="$(find "$work_dir/unpacked" -type f -name 'Godot_v*' | head -n 1)"
	if [[ -z "$found" ]]; then
		echo "В архиве Godot не найден исполняемый файл."
		rm -rf -- "$work_dir"
		return 1
	fi
	mkdir -p -- "$GODOT_LOCAL_DIR"
	cp -f -- "$found" "$GODOT_LOCAL_DIR/$(basename -- "$found")"
	chmod +x "$GODOT_LOCAL_DIR/$(basename -- "$found")"
	rm -rf -- "$work_dir"
	echo "Godot установлен в $GODOT_LOCAL_DIR"
}

# ---------------------------------------------------------------- основной сценарий

HAS_PROJECT=0
if find_project_root; then
	HAS_PROJECT=1
fi

if [[ -z "$GAME_BIN" ]]; then
	# Ни сборки, ни проекта — скачиваем сами: сначала готовую сборку из релиза,
	# если её нет — исходный архив репозитория (потом понадобится Godot).
	if [[ "$HAS_PROJECT" -eq 0 ]]; then
		if ensure_basic_tools; then
			if confirm_or_exit "Игра не найдена. Скачать её с GitHub и установить в $DOWNLOAD_DIR?"; then
				installed=0
				if get_latest_release; then
					if install_release "$LATEST_TAG" "$UPDATE_URL" "$DOWNLOAD_DIR/builds/linux"; then
						installed=1
					fi
				fi
				if [[ "$installed" -eq 0 ]]; then
					echo "Готовой сборки в релизах нет, скачиваю исходный проект."
					if download_source_archive; then
						HAS_PROJECT=1
					fi
				fi
			else
				echo "Скачивание пропущено."
			fi
		fi
	fi
else
	# Игра есть — проверяем обновления
	if get_latest_release; then
		current_version="$CURRENT_VERSION"
		if [[ -r "$GAME_DIR/.game-version" ]]; then
			read -r current_version <"$GAME_DIR/.game-version" || current_version="$CURRENT_VERSION"
		fi
		if version_is_newer "$LATEST_TAG" "$current_version"; then
			if ensure_basic_tools && confirm_or_exit "Доступна версия $LATEST_TAG. Скачать и обновить игру?"; then
				install_release "$LATEST_TAG" "$UPDATE_URL" "$GAME_DIR" || echo "Обновление не удалось; запускаю текущую версию."
			else
				echo "Обновление пропущено; запускаю текущую версию."
			fi
		fi
	fi
fi

# Нет сборки, но есть проект — нужен Godot
if [[ ( -z "$GAME_BIN" || ! -f "$GAME_BIN" ) && "$HAS_PROJECT" -eq 1 ]]; then
	find_godot
	if [[ -z "$GODOT_BIN" ]]; then
		if ensure_basic_tools; then
			install_godot || true
		fi
		find_godot
	fi
fi

# Что именно будем запускать — для проверки библиотек
if [[ -n "$GAME_BIN" && -f "$GAME_BIN" ]]; then
	LDD_TARGET="$GAME_BIN"
elif [[ -n "$GODOT_BIN" ]]; then
	LDD_TARGET="$GODOT_BIN"
fi

if [[ -n "$LDD_TARGET" ]]; then
	missing_libraries="$(find_missing_libraries)"
	if [[ -n "$missing_libraries" ]]; then
		install_runtime_libraries "$missing_libraries" || true
	fi
fi

if [[ -n "$GAME_BIN" && -f "$GAME_BIN" ]]; then
	if [[ ! -x "$GAME_BIN" ]]; then
		chmod +x "$GAME_BIN"
	fi
	echo "Запускаю игру для Linux..."
	cd -- "$GAME_DIR"
	exec "$GAME_BIN" "$@"
fi

if [[ -n "$GODOT_BIN" ]]; then
	# При первом запуске нужно импортировать ресурсы проекта
	if [[ ! -d "$GAME_ROOT/.godot" ]]; then
		echo "Первый запуск: импортирую ресурсы проекта, это может занять несколько минут..."
		if command -v timeout >/dev/null 2>&1; then
			timeout 900 "$GODOT_BIN" --headless --import --path "$GAME_ROOT" >/dev/null 2>&1 || true
		else
			"$GODOT_BIN" --headless --import --path "$GAME_ROOT" >/dev/null 2>&1 || true
		fi
	fi
	echo "Запускаю проект через Godot..."
	exec "$GODOT_BIN" --path "$GAME_ROOT" "$@"
fi

echo "ОШИБКА: Не найдена Linux-сборка, не удалось получить Godot 4 и нет файла project.godot."
echo "Проверьте интернет или положите сборку / проект рядом со скриптом."
exit 1
