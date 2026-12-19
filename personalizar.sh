#!/bin/sh
# Cambia el prefijo MQTT y el circuito de ebusd en los ficheros de Home Assistant del repositorio.
# Uso:     sh personalizar.sh NUEVO_PREFIJO NUEVO_CIRCUITO [PREFIJO_ACTUAL CIRCUITO_ACTUAL]
# Ejemplo: sh personalizar.sh casa/ebusd bass0
# Por defecto parte de domotica/ebusd y bass0 (lo que trae el repositorio).
# Hace una copia de packages/ y dashboards/ antes de tocar nada y comprueba el resultado.
set -e
[ $# -ge 2 ] || { echo "Uso: sh $0 NUEVO_PREFIJO NUEVO_CIRCUITO [PREFIJO_ACTUAL CIRCUITO_ACTUAL]"; exit 1; }
NP="$1"; NC="$2"; OP="${3:-domotica/ebusd}"; OC="${4:-bass0}"
for v in "$NP" "$NC" "$OP" "$OC"; do
  case "$v" in
    ''|*[!A-Za-z0-9_/-]*|/*|*/) echo "Valor no valido: '$v' (solo letras, numeros, _ y -, y / entre palabras)"; exit 1 ;;
  esac
done
case "$NC$OC" in */*) echo "El circuito no puede llevar /"; exit 1 ;; esac
BASE="$(cd "$(dirname "$0")" && pwd)"
DIR="$BASE/homeassistant"
buscar() { find "$DIR/packages" "$DIR/dashboards" -name '*.yaml' 2>/dev/null; }
[ -n "$(buscar | head -n 1)" ] || { echo "No encuentro los ficheros YAML en $DIR"; exit 1; }
OLD="$OP/$OC"; NEW="$NP/$NC"
[ "$OLD" != "$NEW" ] || { echo "Nada que cambiar: ya es $OLD"; exit 0; }
N=$(buscar | while IFS= read -r f; do grep -Fo "$OLD" "$f" || true; done | wc -l)
[ "$N" -gt 0 ] || { echo "No aparece '$OLD' en los ficheros. Revisa PREFIJO_ACTUAL y CIRCUITO_ACTUAL."; exit 1; }
B="$BASE/copia_antes_de_personalizar_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$B"; cp -R "$DIR/packages" "$DIR/dashboards" "$B/"
buscar | while IFS= read -r f; do
  sed "s#$OLD#$NEW#g; s/$OC/$NC/g" "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
echo "Cambiado '$OLD' por '$NEW' ($N apariciones del topic)."
R=$(buscar | while IFS= read -r f; do grep -Fo "$OLD" "$f" || true; done | wc -l)
[ "$R" -eq 0 ] || { echo "AVISO: quedan $R apariciones de '$OLD'. Revisalo."; exit 1; }
echo "Copia de seguridad en: $B"
echo "Comprobacion: ya no queda '$OLD' en los ficheros."
