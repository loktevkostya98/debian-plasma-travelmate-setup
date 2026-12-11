#!/usr/bin/env python3
"""
Сканер ROM-ов для RetroArch на Debian.
Сканирует папки, генерирует плейлисты .lpl и пытается скачать обложки.
"""

import argparse
import os
import json
import shutil
from pathlib import Path
import requests
from urllib.parse import quote

# Маппинг расширений на системы RetroArch
SYSTEM_MAP = {
    ".nes": ("Nintendo - Nintendo Entertainment System", "nes"),
    ".smc": ("Nintendo - Super Nintendo Entertainment System", "snes"),
    ".sfc": ("Nintendo - Super Nintendo Entertainment System", "snes"),
    ".gb": ("Nintendo - Game Boy", "gb"),
    ".gbc": ("Nintendo - Game Boy Color", "gbc"),
    ".gba": ("Nintendo - Game Boy Advance", "gba"),
    ".n64": ("Nintendo - Nintendo 64", "n64"),
    ".z64": ("Nintendo - Nintendo 64", "n64"),
    ".md": ("Sega - Mega Drive - Genesis", "genesis"),
    ".smd": ("Sega - Mega Drive - Genesis", "genesis"),
    ".bin": ("Sega - Mega Drive - Genesis", "genesis"),  # осторожно, много бинов
    ".iso": ("Sony - PlayStation", "psx"),
    ".cue": ("Sony - PlayStation", "psx"),
    ".pbp": ("Sony - PlayStation", "psx"),
    # добавь по надобности
}

THUMB_BASE = "https://thumbnails.libretro.com"

def get_system(ext):
    return SYSTEM_MAP.get(ext.lower())

def sanitize_name(name):
    # убираем корявое расширение и мусор
    return Path(name).stem

def download_cover(system_name, game_name, dest_dir):
    """Пытаемся скачать обложку с thumbnails.libretro.com"""
    # Формат: Named_Boxarts/Game Name.png
    safe_name = game_name.replace("/", "_").replace("&", "_")
    url = f"{THUMB_BASE}/{quote(system_name)}/Named_Boxarts/{quote(safe_name)}.png"
    dest = dest_dir / f"{safe_name}.png"
    if dest.exists():
        return True
    try:
        r = requests.get(url, timeout=10)
        if r.status_code == 200:
            dest.write_bytes(r.content)
            print(f"  Скачал обложку: {game_name}")
            return True
    except Exception as e:
        pass
    return False

def generate_playlist(system, games, playlist_dir):
    """Генерируем .lpl для RetroArch"""
    playlist = {
        "version": "1.5",
        "default_core_path": "",
        "default_core_name": "",
        "label_display_mode": 0,
        "right_thumbnail_mode": 0,
        "left_thumbnail_mode": 0,
        "sort_mode": 0,
        "items": []
    }
    for path, name in games:
        playlist["items"].append({
            "path": str(path),
            "label": name,
            "core_path": "DETECT",
            "core_name": "DETECT",
            "crc32": "DETECT",
            "db_name": f"{system}.lpl"
        })
    out = playlist_dir / f"{system}.lpl"
    out.write_text(json.dumps(playlist, indent=2))
    print(f"Создал плейлист: {out}")

def main():
    parser = argparse.ArgumentParser(description="Сканер игр для RetroArch")
    parser.add_argument("--roms", default=os.path.expanduser("~/Games/ROMs"), help="Папка с ROM-ами")
    parser.add_argument("--playlists", default=os.path.expanduser("~/.config/retroarch/playlists"), help="Куда класть плейлисты")
    parser.add_argument("--thumbs", default=os.path.expanduser("~/.config/retroarch/thumbnails"), help="Папка для обложек")
    parser.add_argument("--download-covers", action="store_true", help="Скачивать обложки")
    args = parser.parse_args()

    roms_path = Path(args.roms)
    if not roms_path.exists():
        print(f"Папка {roms_path} не найдена. Создай и кинь туда ромы.")
        return

    playlist_dir = Path(args.playlists)
    playlist_dir.mkdir(parents=True, exist_ok=True)
    thumbs_dir = Path(args.thumbs)
    thumbs_dir.mkdir(parents=True, exist_ok=True)

    systems = {}
    for root, dirs, files in os.walk(roms_path):
        for f in files:
            ext = Path(f).suffix
            sysinfo = get_system(ext)
            if sysinfo:
                system_name, short = sysinfo
                full = Path(root) / f
                name = sanitize_name(f)
                if system_name not in systems:
                    systems[system_name] = []
                systems[system_name].append((full, name))

                if args.download_covers:
                    sys_thumb = thumbs_dir / system_name / "Named_Boxarts"
                    sys_thumb.mkdir(parents=True, exist_ok=True)
                    download_cover(system_name, name, sys_thumb)

    for system, games in systems.items():
        generate_playlist(system, games, playlist_dir)

    print(f"\nГотово. Найдено систем: {len(systems)}")
    print("Запусти RetroArch и посмотри плейлисты.")

if __name__ == "__main__":
    main()
