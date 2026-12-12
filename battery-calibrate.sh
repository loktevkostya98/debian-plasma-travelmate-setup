#!/usr/bin/env bash
# Калибровка батареи Samsung NP530U3B (и похожих ultrabook)
# Только fuel gauge. Никакого форса токов и обхода защит.

set -euo pipefail

BAT="/sys/class/power_supply/BAT0"
LOG="$HOME/battery-calibrate.log"

if [[ ! -d "$BAT" ]]; then
  echo "Батарея не найдена в $BAT. Пиздец."
  exit 1
fi

echo "=== Калибровка батареи Samsung NP530U3B ===" | tee -a "$LOG"
echo "$(date)" | tee -a "$LOG"

get_status() {
  cat "$BAT/status" 2>/dev/null || echo "Unknown"
}

get_capacity() {
  cat "$BAT/capacity" 2>/dev/null || echo "0"
}

get_voltage() {
  local v
  v=$(cat "$BAT/voltage_now" 2>/dev/null || echo "0")
  echo $((v / 1000))
}

echo "Текущее состояние: $(get_status) | $(get_capacity)% | $(get_voltage) мВ" | tee -a "$LOG"

# Шаг 1: полный заряд
echo ""
echo "ШАГ 1: Заряди до 100% и подержи на зарядке ещё минимум 30 минут."
echo "Подключи зарядку и жди."
while true; do
  status=$(get_status)
  cap=$(get_capacity)
  echo -ne "\rСтатус: $status | $cap%   "
  if [[ "$status" == "Full" || "$cap" -ge 99 ]]; then
    echo -e "\nЗарядка дошла. Держи на зарядке ещё 30 мин (я подожду)."
    sleep 1800
    break
  fi
  sleep 10
done

echo "Зарядка завершена. $(date)" | tee -a "$LOG"

# Шаг 2: разряд до выключения
echo ""
echo "ШАГ 2: Отключи зарядку. Разряжай пока ноут сам не выключится."
echo "Не выключай сам. Пусть сядет до конца."
echo "Когда вырубится — включи обратно от зарядки и дождись 100%."
echo ""
echo "Отключай зарядку сейчас. Нажми Enter когда отключишь."
read -r

echo "Разрядка началась. $(date)" | tee -a "$LOG"
while true; do
  status=$(get_status)
  cap=$(get_capacity)
  volt=$(get_voltage)
  echo -ne "\rРазряд: $status | $cap% | ${volt} мВ   "
  echo "$(date) | $status | $cap% | ${volt} мВ" >> "$LOG"
  if [[ "$status" == "Discharging" && "$cap" -le 5 ]]; then
    echo -e "\nЁмкость низкая. Скоро выключится. Не трогай."
  fi
  sleep 30
done
