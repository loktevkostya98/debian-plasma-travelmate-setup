#!/usr/bin/env bash
set -euo pipefail

echo "=== Debian 13 Plasma Setup for Samsung NP530U3B ==="
echo "Заебумба начинается... (i3 / 8GB)"

# Проверка root
if [[ $EUID -eq 0 ]]; then
  echo "Не запускай под root, бля. Обычный юзер."
  exit 1
fi

# Включаем non-free и contrib если нет
if ! grep -q "non-free" /etc/apt/sources.list; then
  echo "Добавляю non-free/contrib..."
  sudo sed -i 's/main$/main contrib non-free non-free-firmware/' /etc/apt/sources.list
fi

# Backports
if ! grep -q "trixie-backports" /etc/apt/sources.list; then
  echo "deb http://deb.debian.org/debian trixie-backports main contrib non-free non-free-firmware" | sudo tee -a /etc/apt/sources.list
fi

sudo apt update

echo "=== Ставлю Plasma и базовый софт ==="
sudo apt install -y \
  task-kde-desktop \
  plasma-desktop \
  sddm \
  firefox-esr \
  vlc \
  libreoffice \
  gimp \
  krita \
  kdenlive \
  obs-studio \
  steam \
  wine \
  lutris \
  flatpak \
  git \
  curl \
  wget \
  zsh \
  starship \
  neovim \
  micro \
  htop \
  btop \
  tlp \
  tlp-rdw \
  powertop \
  firmware-linux \
  firmware-misc-nonfree \
  intel-media-va-driver \
  mesa-vulkan-drivers \
  python3 \
  python3-pip \
  python3-requests \
  retroarch \
  libretro-* \
  || true

# Включаем tlp
sudo systemctl enable --now tlp || true

# Flatpak flathub
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo || true

echo "=== Настройка терминала (zsh + starship) ==="
# Делаем zsh дефолтным
sudo chsh -s $(which zsh) $USER || true

# Starship инит
mkdir -p ~/.config
if ! grep -q "starship" ~/.zshrc 2>/dev/null; then
  echo 'eval "$(starship init zsh)"' >> ~/.zshrc
fi

# Простой пиздатый starship конфиг
cat > ~/.config/starship.toml << 'EOF'
# Пиздатый минимал промпт
format = "$username$hostname$directory$git_branch$git_status$cmd_duration$line_break$character"

[character]
success_symbol = "[❯](bold green)"
error_symbol = "[❯](bold red)"

[directory]
style = "bold cyan"

[git_branch]
style = "bold purple"

[cmd_duration]
style = "bold yellow"
EOF

# Полезные алиасы
cat >> ~/.zshrc << 'EOF'

# Полезные алиасы
alias ll='ls -la'
alias la='ls -A'
alias l='ls -CF'
alias ..='cd ..'
alias ...='cd ../..'
alias update='sudo apt update && sudo apt upgrade -y'
alias install='sudo apt install'
alias search='apt search'
alias cls='clear'
EOF

echo "=== Создаю папки для игр ==="
mkdir -p ~/Games/ROMs
mkdir -p ~/bin
mkdir -p ~/.local/share/applications

# Копируем сканер если клонировали репу
if [[ -f game_scanner.py ]]; then
  cp game_scanner.py ~/bin/
  chmod +x ~/bin/game_scanner.py
else
  curl -fsSL https://raw.githubusercontent.com/loktevkostya98/debian-plasma-travelmate-setup/main/game_scanner.py -o ~/bin/game_scanner.py
  chmod +x ~/bin/game_scanner.py
fi

# Калибровка батареи
curl -fsSL https://raw.githubusercontent.com/loktevkostya98/debian-plasma-travelmate-setup/main/battery-calibrate.sh -o ~/bin/battery-calibrate.sh
chmod +x ~/bin/battery-calibrate.sh

# Ярлык для калибровки батареи
cat > ~/.local/share/applications/battery-calibrate.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=Калибровка батареи
Comment=Калибровка fuel gauge батареи Samsung NP530U3B
Exec=konsole -e %h/bin/battery-calibrate.sh
Icon=battery
Terminal=false
Categories=System;Utility;
EOF

echo "=== Настраиваю автозапуск сканера ==="
mkdir -p ~/.config/systemd/user
mkdir -p ~/.config/autostart

# Systemd user service
curl -fsSL https://raw.githubusercontent.com/loktevkostya98/debian-plasma-travelmate-setup/main/configs/game-scanner.service -o ~/.config/systemd/user/game-scanner.service
systemctl --user daemon-reload
systemctl --user enable --now game-scanner.service || true

# Plasma autostart desktop (на всякий случай)
curl -fsSL https://raw.githubusercontent.com/loktevkostya98/debian-plasma-travelmate-setup/main/configs/game-scanner.desktop -o ~/.config/autostart/game-scanner.desktop

echo "=== Готово! ==="
echo "Перезагрузись и выбери Plasma в логине."
echo "ROM-ы клади в ~/Games/ROMs/<система>/"
echo "Сканер сам запустится при старте сессии."
echo "Калибровка батареи: в меню приложений ищи \"Калибровка батареи\" или запусти ~/bin/battery-calibrate.sh"
echo "Заебумба завершена."
