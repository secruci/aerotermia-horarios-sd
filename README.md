# Horarios de aerotermia Saunier Duval con ebusd y Home Assistant

Panel para ver y cambiar desde Home Assistant los programas semanales de **calefacción**, **agua caliente (ACS)** y **reducción de ruido** de una aerotermia, a través del bus eBUS.

| Calefacción | Agua caliente | Reducción de ruido |
|---|---|---|
| ![Calefacción](imagenes/calefaccion.png) | ![ACS](imagenes/acs.png) | ![Ruido](imagenes/ruido.png) |

## ⚠️ Léelo antes de tocar nada

- **Esta modificación se ha hecho con ayuda de una inteligencia artificial** (Claude, de Anthropic). Parte del código y de las instrucciones las ha escrito la IA y las ha ido probando el autor en **una sola instalación**. No se ha probado en otros equipos.
- Está basada en el trabajo de **[edudele](https://github.com/edudele/ebusd-configuration)** (licencia GPL-3.0). Yo no soy su autor ni tengo relación con él.
- Los botones de **Guardar** **escriben en el termostato de tu casa**. Si algo sale mal puedes dejar la calefacción o el agua caliente con un horario que no esperas.
- **Úsalo bajo tu responsabilidad.** Haz copias de seguridad y no sigas si algo de las comprobaciones no coincide.
- Utiliza la IA para que te ayude en todo el proceso, que verifique ella todo antes de hacer nada.

## Qué hace
- Muestra la semana completa en barras de 24 horas, con color según el programa o la temperatura.
- Permite cargar, editar y guardar un día, con un aviso del resultado.
- Calefacción: copia un día a otros. Ruido: guarda en varios días a la vez.
- Tras guardar, vuelve a leer el termostato y comprueba que las horas coinciden.
- **Barras de progreso** al leer, guardar y copiar (con *Bar Card*).

## En qué está basado
- **Aerotermia Saunier Duval** (del grupo Vaillant; en el bus aparece como `Vaillant`). Unidad exterior `HMU00` y termostato `BASS0`.
- **[ebusd](https://github.com/john30/ebusd) 24.1** en Docker, con un adaptador eBUS por red y MQTT hacia Home Assistant.
- **[edudele/ebusd-configuration](https://github.com/edudele/ebusd-configuration)**: de ahí salen las definiciones de horarios. Aquí se adaptan a los archivos antiguos de ebusd (`ebusd-2.1.x`), para no tener que actualizar nada.

## Probado con

| Componente | Versión / modelo |
|---|---|
| ebusd | 24.1 (Docker) |
| Home Assistant | 2025.10 o posterior |
| Unidad exterior / termostato | `HMU00` / `BASS0` (Saunier Duval, aparece como `Vaillant` en el bus) |
| Conexión eBUS | Adaptador por red, MQTT hacia Home Assistant |
| Archivos de configuración de ebusd | Formato antiguo (`ebusd-2.1.x`). Los mensajes de ruido se llaman `silentTimer.<Día>`; en el formato nuevo se llaman `SilentTimer_<Día><n>` y la pestaña Ruido no los lee. Sin probar con el formato nuevo |
| Tarjetas de HA | *Bar Card* (barras de progreso) |

## Instalación

Sigue **[INSTALACION.md](INSTALACION.md)**: son 9 pasos (del 0 al 8), con copias de seguridad y comprobaciones antes de escribir nada en el termostato. Si tu prefijo MQTT o tu circuito no son `domotica/ebusd` y `bass0`, usa `sh personalizar.sh TU_PREFIJO TU_CIRCUITO` (Paso 5).

## Cómo usarlo

- **Calefacción:** `00:00-05:30@20, 05:30-24:00@22` (hora de inicio, hora de fin, `@` y temperatura). Hasta 12 franjas. Usa siempre dos cifras (`06:30`, no `6:30`).
- **ACS:** hasta 3 franjas con los selectores de hora.
- **Ruido:** `00:00-11:00, 14:00-24:00`. Para terminar a medianoche, `24:00`.
- Para **copiar a otros días**, marca los días y pulsa **Copiar** (calefacción) o **Guardar** (ruido). Lo que guardes **sustituye** lo que tuvieran esos días.

## Problemas habituales

| Síntoma | Qué hacer |
|---|---|
| *Entidad no encontrada* | El paquete no se cargó. Revisa `configuration.yaml` y reinicia Home Assistant. |
| ebusd da `missing argument, circuit` | Restaura la copia del Paso 4 y repite con el instalador de este repositorio. |
| Barras vacías o «Sin franjas» | Pulsa **Actualizar horarios** y espera dos minutos. |
| Aviso rojo al guardar | Lee el mensaje: suele ser un formato de hora incorrecto. |

## Para volver a como estaba

1. **ebusd:** copia `15.bass0.csv.COPIA-ANTES-DE-HORARIOS` sobre `15.bass0.csv` y reinicia ebusd.
2. **Home Assistant:** quita las tres líneas de `packages:` y el bloque `dashboards:`, o restaura la copia del Paso 1c.

## Licencia y créditos
GPL-3.0 (ver `LICENSE`), la misma del proyecto de origen. Créditos a **edudele/ebusd-configuration** y a **ebusd** (John30). Modificación realizada con ayuda de Claude (Anthropic).
