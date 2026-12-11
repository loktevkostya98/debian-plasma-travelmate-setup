# Debian 13 Plasma Setup for TravelMate

Одна команда — и у тебя настроенный Plasma + полезный софт + терминал + RetroArch + сканер игр с обложками.

## Быстрый старт

```bash
curl -fsSL https://raw.githubusercontent.com/loktevkostya98/debian-plasma-travelmate-setup/main/setup.sh | bash
```

Или клонировать:

```bash
git clone https://github.com/loktevkostya98/debian-plasma-travelmate-setup.git
cd debian-plasma-travelmate-setup
chmod +x setup.sh
./setup.sh
```

## Что делает

- Включает non-free, contrib, backports
- Ставит Plasma + кучу полезного софта (браузер, офис, медиа, дев-тулзы, tlp, и т.д.)
- Настраивает zsh + starship с пиздатым промптом
- Ставит RetroArch + коры
- Кладёт Python-скрипт `game_scanner.py` для скана ROM-ов, генерации плейлистов RetroArch и скачивания обложек/описаний

## После установки

Перезагрузись в Plasma сессию.

ROM-ы клади в `~/Games/ROMs/<system>/`

Запусти сканер:

```bash
python3 ~/bin/game_scanner.py --roms ~/Games/ROMs --download-covers
```

## Настройка терминала

Стоит zsh + starship. Конфиги в `~/.config/starship.toml` и `~/.zshrc`.

Заебумба получилось. Если что не так — пиши.
