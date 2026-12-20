# Changelog

## Sin publicar
- Reducción de ruido adaptada a los archivos antiguos de ebusd (`silentTimer.*`):
  - Quitados los 21 sensores `ruido_horario_*`, que leían topics `SilentTimer_*` que no existen en ese formato y nunca recibían datos.
  - Los resúmenes `ruido_resumen_*` se calculan ahora desde `sensor.ruido_franjas`, que rellena el script "Ruido - Leer todas las franjas".
  - Los scripts genéricos de ACS/Refrigeración ya no incluyen el programa "Reducción de ruido" (tenía su propia pestaña).
  - "Activar toda la semana" reutiliza el guardado verificado de la pestaña Ruido. Probado en un BASS0 con ebusd 24.1: con desde 14:00 y hasta 11:00 (cruza la medianoche) graba las dos franjas en los 7 días. Con una sola franja no probado desde este script (sí desde la pestaña Ruido).
  - "Desactivar toda la semana" ya no intenta escribir en un mensaje inexistente: solo avisa.
  - Solo soporta los nombres de ruido del formato antiguo de ebusd (`silentTimer.<Día>`). El formato nuevo usa `SilentTimer_<Día><n>` (hasta 12 franjas por día), que este repo no lee.
  - Tras actualizar, borra a mano las entidades huérfanas `sensor.ruido_horario_*` (Ajustes → Dispositivos y servicios → Entidades).
- Cabecera de `aerotermia_horarios_sd.yaml` corregida (ya no menciona un generador que no está en el repositorio ni "Vaillant").
- Nuevo `personalizar.sh` para cambiar prefijo MQTT y circuito, con copia de seguridad y comprobación.
- `instalar_horarios.sh` usa la misma comprobación de duplicados que el README (2c).
- README dividido: `INSTALACION.md` con la guía y tabla "Probado con".
- Comprobación automática de YAML y scripts (GitHub Actions).

## 1.0.0
- Primera versión publicada.
