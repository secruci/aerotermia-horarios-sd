# Horarios de aerotermia Saunier Duval con ebusd y Home Assistant

Panel para ver y cambiar desde Home Assistant los programas semanales de **calefacción**, **agua caliente (ACS)** y **reducción de ruido** de una aerotermia, a través del bus eBUS.

## Capturas
| Calefacción | Agua caliente | Reducción de ruido |
|---|---|---|
| ![Calefacción](imagenes/calefaccion.png) | ![ACS](imagenes/acs.png) | ![Ruido](imagenes/ruido.png) |

## Qué hace
- Semana completa en barras de 24 horas, con el color según el programa o la temperatura.
- Cargar, editar y guardar un día, con aviso del resultado.
- Calefacción: copiar un día a otros. Ruido: guardar en varios días a la vez.
- Tras guardar, vuelve a leer el equipo y compara las horas.

## En qué está basado
- **Aerotermia Saunier Duval** (grupo Vaillant; en el bus aparece como `MF=Vaillant`). Unidad `HMU00` y termostato `BASS0` (SW 0217).
- **[ebusd](https://github.com/john30/ebusd) 24.1** en Docker, con adaptador eBUS por red y MQTT.
- **[edudele/ebusd-configuration](https://github.com/edudele/ebusd-configuration)**: de ahí salen las definiciones de horarios (`b555`) y el paquete base. Aquí se adaptan a los CSV antiguos (`ebusd-2.1.x`) sin actualizar nada.

## Requisitos
- ebusd funcionando, con tu termostato detectado y MQTT en JSON.
- CSV en formato `ebusd-2.1.x`. Para el ruido, mensajes `silentTimer.*` activos.
- Home Assistant 2025.10 o posterior. No necesita tarjetas de HACS.

## Instalación

### 1. ebusd
Averigua qué archivo carga tu termostato (`ebusctl info`, línea `address 15`). Copia la carpeta `ebusd/` a ese equipo y ejecuta:

```bash
sh instalar_horarios.sh /ruta/a/ebusd-2.1.x/en/vaillant/15.bass0.csv
docker compose restart ebusd
```

Comprueba (solo lectura):

```bash
docker compose exec ebusd ebusctl read -f -c bass0 Z1TimerHeatSlots
docker compose exec ebusd ebusctl read -f -c bass0 HwcTimer_Monday0
```

Para volver atrás, copia `15.bass0.csv.antes_horarios` sobre el original y reinicia.

### 2. Home Assistant
Copia `homeassistant/packages/` y `homeassistant/dashboards/` dentro de `/config/`.

## Configuración
En `configuration.yaml` (si ya tienes `homeassistant:` o `lovelace:`, añade solo las líneas de dentro):

```yaml
homeassistant:
  packages:
    aerotermia_horarios_sd: !include packages/aerotermia_horarios_sd.yaml
    copiar_horarios: !include packages/copiar_horarios.yaml
    ruido_edicion: !include packages/ruido_edicion.yaml

lovelace:
  dashboards:
    aerotermia-horarios:
      mode: yaml
      filename: dashboards/aerotermia_horarios.yaml
      title: Aerotermia Horarios
      icon: mdi:radiator
      show_in_sidebar: true
```

Después: `ha core check && ha core restart`.

### Si tu circuito o prefijo MQTT son otros
Los archivos usan el prefijo `domotica/ebusd` y el circuito `bass0`. Cámbialos antes de copiar:

```bash
sed -i 's#domotica/ebusd/bass0#TU_PREFIJO/TU_CIRCUITO#g; s/bass0/TU_CIRCUITO/g' homeassistant/packages/*.yaml homeassistant/dashboards/*.yaml
```

## Uso
1. Pulsa **Actualizar horarios** y espera un par de minutos.
2. Elige un día y pulsa **Cargar**.
3. Cambia las franjas:
   - Calefacción: `00:00-05:30@20, 05:30-24:00@22` (hasta 12).
   - ACS: hasta 3 franjas con los selectores de hora.
   - Ruido: `00:00-11:00, 14:00-24:00` (el equipo anuncia hasta 12).
4. Pulsa **Guardar** y espera el aviso.

## Avisos
- Guardar **escribe en el termostato**. Apunta tus horarios antes. Úsalo bajo tu responsabilidad.
- **ACS:** se escriben las horas sin temperatura y no está verificado que el equipo conserve la suya. Compruébalo tras el primer guardado.
- La reducción de ruido del paquete base (`SilentTimer_*`) no se usa; este panel usa `silentTimer.*`.

## Problemas habituales
- **Entidad no encontrada:** el paquete no se ha cargado. Revisa `configuration.yaml` y reinicia.
- **`missing argument, circuit` en ebusd:** restaura la copia y usa el instalador de este repositorio.
- **Sin datos:** pulsa *Actualizar horarios* y mira los registros de ebusd.

## Licencia
GPL-3.0 (ver `LICENSE`), la misma del proyecto de origen.
