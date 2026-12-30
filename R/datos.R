#' Estados de México, países vecinos y cobertura de agua entubada
#'
#' `estados_mx` trae los 32 estados como polígonos simplificados, para mapas y
#' no para medir áreas. `fondo_mx` trae los países vecinos. `cobertura_mx`
#' trae, para los 2,469 municipios en 2020, la población y el porcentaje de
#' personas en viviendas sin agua entubada y sin drenaje.
#'
#' @format `estados_mx` y `fondo_mx` son objetos `sf` en EPSG:4326, con
#'   `cve_ent` y `nombre_estado` en el primero. `cobertura_mx` es un data frame
#'   con `cvegeo`, `cve_ent`, `nombre_estado`, `nombre_municipio`, `poblacion`,
#'   `sin_agua_entubada` y `sin_drenaje`.
#' @source Límites del INEGI, por medio del paquete mxmaps. Países vecinos de
#'   Natural Earth. Cobertura del CONAPO, índice de marginación 2020, con base en
#'   el Censo del INEGI.
#' @rdname geografia
#' @keywords datasets
"estados_mx"
#' @rdname geografia
"fondo_mx"
#' @rdname geografia
"cobertura_mx"

#' Hogares de ejemplo (datos inventados)
#'
#' 2,304 hogares inventados con la forma de la base de Hogar de la ENSANUT
#' 2021: 12 hogares en cada una de 6 UPM por estado, las 12 preguntas HWISE
#' con las claves `h0801` a `h0812` y códigos de 1 (nunca) a 5 (siempre),
#' estrato, factor de expansión y si la vivienda tiene agua entubada. Sirven
#' para probar el paquete; **no describen a ningún hogar real** ni deben usarse
#' para sacar conclusiones.
#'
#' @format Un data frame con `folio`, `upm` (13 dígitos, como texto),
#'   `estrato`, `ponde_f`, `entubada` (1 = sí) y `h0801` a `h0812`.
#' @source Simulados con `data-raw/hogares_ejemplo.R`.
#' @examples
#' head(hogares_ejemplo)
"hogares_ejemplo"
