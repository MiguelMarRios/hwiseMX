# Changelog

## hwiseMX 0.4.2

- Cambia la licencia de MIT a AGPL-3. Para productos cerrados hay
  licencia comercial con el autor, y los nombres y logos no van
  incluidos: ver COMERCIAL.md.

## hwiseMX 0.4.1

- [`estimar_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/estimar_agua.md)
  y
  [`brecha_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/brecha_agua.md)
  dicen cuántos hogares quedan fuera por falta de dato y qué parte de la
  población son.
- Cuando todos los hogares de un área contestaron igual, el error queda
  vacío y la precisión es “baja”. Antes salía “alta”.
- `upms` cuenta bien cuando la clave de UPM se repite entre estratos.
- Un estrato vacío detiene la función con un mensaje claro.

## hwiseMX 0.4.0

- El paquete se llamaba aguamx. Las funciones se llaman igual: en tu
  código sólo cambia
  [`library(aguamx)`](https://rdrr.io/r/base/library.html) por
  [`library(hwiseMX)`](https://github.com/MiguelMarRios/hwiseMX).
- [`estimar_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/estimar_agua.md),
  [`mapa_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md)
  y las demás dan los mismos resultados que en aguamx 0.3.0.
- La documentación aclara que es un paquete independiente: no es una
  herramienta oficial de la red HWISE ni del INSP.
