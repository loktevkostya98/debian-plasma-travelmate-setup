# Debian 13 Plasma Setup for Samsung NP530U3B

Одна команда — и у тебя настроенный Plasma + полезный софт + терминал + RetroArch + сканер игр с обложками.

Под i3 + 8GB оперативки на Samsung NP530U3B.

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
- **Настраивает автоматический запуск сканера при старте сессии** (systemd user service + Plasma autostart)
- Ставит скрипт калибровки батареи + ярлык в меню приложений

## После установки

Перезагрузись в Plasma сессию.

ROM-ы клади в `~/Games/ROMs/<system>/`

Сканер **сам запустится** при входе в систему и обновит плейлисты + попытается скачать обложки.

Ручной запуск если надо:

```bash
python3 ~/bin/game_scanner.py --roms ~/Games/ROMs --download-covers
```

### Калибровка батареи

В меню приложений появится ярлык **Калибровка батареи** (запускает в консоли).

Или вручную:

```bash
~/bin/battery-calibrate.sh
```

## Настройка терминала

Стоит zsh + starship. Конфиги в `~/.config/starship.toml` и `~/.zshrc`.

## Автозапуск сканера

Включён через:
- `systemctl --user status game-scanner` — статус
- Файл: `~/.config/systemd/user/game-scanner.service`
- И Plasma autostart: `~/.config/autostart/game-scanner.desktop`

Заебумба получилось. Если что не так — пиши.
