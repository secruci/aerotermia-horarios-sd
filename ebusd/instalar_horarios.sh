#!/bin/sh
set -e
F="$1"; ADD="$(dirname "$0")/horarios_b555.csv"
[ -f "$F" ] && [ -f "$ADD" ] || { echo "Falta el CSV de termostato o horarios_b555.csv"; exit 1; }
[ "$(grep -cE 'Z1TimerHeat|Z1TimerCool|HwcTimer' "$F")" -eq 0 ] || { echo "Ya hay horarios definidos en $F, no hago nada"; exit 1; }
cp "$F" "$F.antes_horarios"
awk -v add="$ADD" '!done && /^\*/ { print "*r,,,,,,,,,,,,,"; print "*w,,,,,,,,,,,,,"; while ((getline l < add) > 0) print l; done=1 } { print }' "$F.antes_horarios" > "$F"
echo "Hecho: $(grep -cE 'Z1TimerHeat|Z1TimerCool|HwcTimer' "$F") lineas"
