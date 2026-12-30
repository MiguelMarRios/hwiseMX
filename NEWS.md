# hwiseMX 0.4.2

* Cambia la licencia de MIT a AGPL-3. Para productos cerrados hay licencia comercial con el autor, y los nombres y logos no van incluidos: ver COMERCIAL.md.

# hwiseMX 0.4.1

* `estimar_agua()` y `brecha_agua()` dicen cuántos hogares quedan fuera por falta de dato y qué parte de la población son.
* Cuando todos los hogares de un área contestaron igual, el error queda vacío y la precisión es "baja". Antes salía "alta".
* `upms` cuenta bien cuando la clave de UPM se repite entre estratos.
* Un estrato vacío detiene la función con un mensaje claro.

# hwiseMX 0.4.0

* El paquete se llamaba aguamx. Las funciones se llaman igual: en tu código sólo cambia `library(aguamx)` por `library(hwiseMX)`.
* `estimar_agua()`, `mapa_agua()` y las demás dan los mismos resultados que en aguamx 0.3.0.
* La documentación aclara que es un paquete independiente: no es una herramienta oficial de la red HWISE ni del INSP.

# aguamx 0.3.0

* `consultar_claves_ensanut()`: las claves de 2021 a 2025 están verificadas en el diccionario oficial de cada base. Antes sólo 2021 y dos de 2022.
* `leer_ensanut_agua()` deja sin puntaje a quien contestó "no sabe" (99) o "no aplica" (88), como hace el INSP. Antes se detenía.
* El paquete nuevo ensanutMX descarga la ENSANUT y agrega la HWISE.

# aguamx 0.2.2

* `mapa_interactivo()` usa el mapa claro de Esri. El de CARTO ahora pide una clave.
* Guía nueva: `vignette("aguamx")`.
* `citation("aguamx")` da la versión instalada.

# aguamx 0.2.1

* Los estratos se pasan como números a survey: las versiones anteriores a 4.4-3 calculaban mal los estratos de texto con una sola UPM y llenaban la consola de advertencias.

# aguamx 0.2.0

* Todo el paquete pasa al español: funciones, argumentos, mensajes y ayuda.
  - `hwise_score()` ahora es `calcular_hwise()` y agrega las columnas a tus datos.
  - `hwise_compare()` ahora es `comparar_hwise()`; `hwise_items()`, `items_hwise()`;
    `check_weights()`, `revisar_ponderador()`; `clave_desde_upm()`, `territorio_desde_upm()`.
* Las preguntas usan nombres en español (`preocupacion`, `planes`, `manos`, `beber`…).
* Usa {territorioMX} para claves y nombres de estados y municipios. Los mapas aceptan nombres de estado.
* Mensajes que explican cuántos hogares quedaron en cada grupo y qué estimaciones son poco precisas.
* Nuevos datos inventados para practicar: `hogares_ejemplo`.

# aguamx 0.1.0

* `brecha_agua()`, `estimar_agua()`, mapas por estado y lectura de la UPM.

# aguamx 0.0.0.9000

* Primeras funciones: HWISE-12, HWISE-4, versión de 5 preguntas, comparación y revisión de ponderadores.
