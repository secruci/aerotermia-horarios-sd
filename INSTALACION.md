# Instalación paso a paso

← Volver al [README](README.md)

Está escrita para quien no es técnico. Los textos en recuadro negro son **órdenes que se copian y se pegan** en una consola (una ventana de texto del ordenador). No hace falta entenderlas; sí leer qué hace cada una.

> **Regla de oro:** si en cualquier comprobación el resultado **no se parece** al que se indica, **para**. No sigas con los pasos siguientes. Lo mejor es preguntar antes de seguir.

## Paso 0 · Qué necesitas tener a mano

1. Acceso a la **consola del ordenador donde funciona ebusd** (en el autor, un contenedor en Proxmox).
2. Acceso a **tus archivos de Home Assistant** (un editor de archivos o la consola de Home Assistant).
3. Las tarjetas **Bar Card** y **card_mod**, instaladas desde HACS. La primera dibuja las barras de progreso y la segunda las hace parpadear al terminar; sin ellas, el resto del panel funciona.
4. Unos 30–45 minutos y no tener a nadie dependiendo de la calefacción en ese rato.

## Paso 1 · Copias de seguridad (obligatorio)

Una copia es una segunda versión guardada por si hay que volver atrás.

**1a. Copia de ebusd.** En la consola de ebusd, cambia `/docker/ebusd` por la carpeta donde tengas ebusd:

```bash
cp -a /docker/ebusd /docker/ebusd.copia-$(date +%F)
```

Crea una carpeta nueva con el mismo contenido y la fecha de hoy.

**1b. Copia del archivo del termostato.** Es el más importante. Primero localiza dónde está (lo explica el Paso 2); después, desde su carpeta:

```bash
cp 15.bass0.csv 15.bass0.csv.COPIA-ANTES-DE-HORARIOS
```

(Si tu archivo tiene otro nombre, usa el tuyo.) El instalador también hace una copia automática, pero **hazla tú igualmente**.

**1c. Copia de Home Assistant.** En *Ajustes → Sistema → Copias de seguridad → Crear copia de seguridad*. Espera a que termine.

## Paso 2 · Comprobar si tu instalación es compatible

Solo si **todo** coincide, continúa.

**2a. ¿Funciona ebusd y qué versión tienes?** En la consola de ebusd (desde la carpeta donde está tu `docker-compose.yml`):

```bash
docker compose exec ebusd ebusctl info
```

Debe aparecer algo parecido a:

```
version: ebusd 24.1...
signal: acquired
address 15: slave #2, scanned "MF=Vaillant;ID=BASS0;...", loaded "vaillant/15.bass0.csv"
```

| Qué mirar | Debe ser | Si no |
|---|---|---|
| `signal` | `acquired` | ebusd no está comunicando. **No sigas.** |
| `version` | 24.x (probado con 24.1) | Con otra versión puede funcionar o no. Es bajo tu riesgo. |
| `address 15 … ID=` | `BASS0` | Con otro termostato **no es compatible.** No sigas. |
| `loaded` | un archivo `vaillant/15.…csv` | Si no dice `loaded`, ebusd no reconoce tu termostato. **No sigas.** |

Apunta el nombre exacto del archivo `loaded` (aquí `15.bass0.csv`).

**2b. Localiza ese archivo y mira su formato.**

```bash
find /docker/ebusd -name '15.bass0.csv'
head -4 /ruta/que/te-salga/15.bass0.csv
```

La primera línea debe empezar así (los `#` son comentarios de la cabecera):

```
# type (r[1-9];w;u),circuit,name,[comment],[QQ],ZZ,PBSB,[ID],field1,...
```

y entre las 4 primeras líneas debe haber una que empiece por `*r,,,,,,B524`. Si es muy distinta, tu archivo es de otro formato. **No sigas.**

**2c. ¿Ya tiene horarios instalados?**

```bash
grep -cE 'Z1TimerHeat|Z1TimerCool|HwcTimer' /ruta/del/15.bass0.csv
```

Debe salir **`0`**. Si sale otro número, ya hay horarios definidos y **no deben instalarse por duplicado**. Para.

**2d. Para la reducción de ruido** (opcional):

```bash
grep -c 'silentTimer' /ruta/del/15.bass0.csv
```

Si sale `0`, esa pestaña no funcionará con tu archivo; el resto sí.

**2e. ¿MQTT en el formato correcto?** En la consola donde tengas `mosquitto_sub` (cambia usuario y contraseña por los de tu MQTT):

```bash
mosquitto_sub -h IP_DE_TU_MQTT -u 'USUARIO' -P 'CONTRASEÑA' -t 'domotica/ebusd/bass0/silentTimer.Monday' -C 1 -W 20
```

> Esta orden deja tu contraseña en el historial de la consola. Al terminar, bórralo con `history -c` o ejecútala desde una consola que no guarde historial.

(deja la consola abierta y, en otra, pulsa en Home Assistant el botón de actualizar de tus sensores, o espera). Debe llegar un texto con llaves `{ ... }` y dentro `"value"`. Fíjate también en el **prefijo** de la dirección: aquí es `domotica/ebusd` y el circuito es `bass0`. **Si el tuyo es otro**, anótalo: lo cambiarás en el Paso 5.

**2f. ¿Home Assistant es compatible?**
- En *Ajustes → Acerca de* la versión debe ser **2025.10 o posterior**.
- Abre `configuration.yaml`. Debe poder usar «paquetes» (busca `packages:`). Si no los usas, el Paso 6 explica cómo añadirlos.
- Busca si ya tienes entidades o archivos con estos nombres, para no pisarlos:

```bash
grep -rnE "ruido_editar|ruido_franjas|calefaccion_horario|acs_horario|copiar_calef" /config --include=*.yaml
```

Lo normal es que **no salga nada**. Si sale algo tuyo, no sigas sin revisarlo.

## Paso 3 · Decidir si continúas

Si en el Paso 2 todo coincide, sigue. Si algo no, **no modifiques ningún archivo**. Aún no has cambiado nada.

## Paso 4 · Instalar en ebusd

1. Descarga este repositorio (botón verde **Code → Download ZIP**) y descomprímelo.
2. Copia a la consola de ebusd los dos archivos de la carpeta `ebusd/` (`horarios_b555.csv` e `instalar_horarios.sh`), **en la misma carpeta**. Si no sabes copiarlos, abre cada uno, copia su contenido y crea el archivo con `nano`.
3. Ejecuta el instalador, con la ruta de **tu** archivo:

```bash
sh instalar_horarios.sh /ruta/de/tu/15.bass0.csv
```

Debe decir `Hecho: 150 lineas`. Si dice otra cosa, **no reinicies nada**.

4. Reinicia ebusd y espera un minuto:

```bash
docker compose restart ebusd
sleep 60
```

5. Comprueba:

```bash
docker compose exec ebusd ebusctl info
docker compose exec ebusd ebusctl read -f -c bass0 Z1TimerHeatSlots
docker compose exec ebusd ebusctl read -f -c bass0 HwcTimer_Monday0
```

Resultado correcto: en `address 15` sigue apareciendo `loaded "vaillant/15.bass0.csv"`, el número de `messages` ha subido, y las dos lecturas muestran el número de franjas y unas horas. Compáralas con la pantalla de tu termostato.

**Si algo falla**, vuelve atrás copiando tu archivo de copia sobre el original y reinicia:

```bash
cp 15.bass0.csv.COPIA-ANTES-DE-HORARIOS 15.bass0.csv
docker compose restart ebusd
```

## Paso 5 · Si tu prefijo o circuito son distintos

Solo si en el 2e viste valores diferentes a `domotica/ebusd` y `bass0`. En la carpeta del repositorio, ejecuta (cambia `TU_PREFIJO` y `TU_CIRCUITO`):

```bash
sh personalizar.sh TU_PREFIJO TU_CIRCUITO
```

El script hace una copia de seguridad de `packages/` y `dashboards/`, cambia los topics y comprueba que no queda ningún resto. Ejemplo: `sh personalizar.sh casa/ebusd bass0`.

## Paso 6 · Instalar en Home Assistant

1. Copia los **tres** archivos de `homeassistant/packages/` a la carpeta `/config/packages/` (créala si no existe).
2. Copia `homeassistant/dashboards/aerotermia_horarios.yaml` a `/config/dashboards/` (créala si no existe).
3. Abre `configuration.yaml` y añade, respetando los espacios. Si ya tienes `homeassistant:` o `lovelace:`, **no los repitas**: añade solo las líneas de dentro.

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

4. Comprueba la configuración y **reinicia** Home Assistant:
   *Herramientas para desarrolladores → YAML → Comprobar configuración* y después *Reiniciar*.

Si la comprobación da error, **no reinicies**: revisa los espacios o quita las líneas que añadiste.

## Paso 7 · Primeras pruebas (sin riesgo)

1. En el menú aparecerá **Aerotermia Horarios**. Pulsa **Actualizar horarios** en cada pestaña y espera un par de minutos.
2. Comprueba que las barras coinciden con las horas de tu termostato.
3. Elige un día y pulsa **Cargar**. Debe aparecer un aviso verde.

Mientras lee, una **barra de progreso** muestra cuánto falta. Hasta aquí no se ha escrito nada en el termostato.

## Paso 8 · Primer guardado (con cuidado)

1. **Apunta o haz una foto** de los horarios del termostato.
2. Elige un día, **sin cambiar nada**, y pulsa **Guardar**.
3. Espera el aviso verde y comprueba en el termostato que no ha cambiado.
4. **ACS:** mira especialmente que la **temperatura** de cada franja sigue igual. El panel guarda solo las horas y no está comprobado que el equipo conserve la temperatura.
5. Solo entonces prueba un cambio pequeño en **un único día**.
