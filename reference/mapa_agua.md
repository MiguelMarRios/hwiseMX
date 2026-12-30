# Mapas de inseguridad hídrica por estado

`mapa_agua()` colorea cada estado según una proporción y raya los
estados cuya estimación es poco precisa. `mapa_brecha()` cruza la
inseguridad hídrica con la falta de agua entubada de
[cobertura_mx](https://miguelmarrios.github.io/hwiseMX/reference/geografia.md).
`mapa_interactivo()` dibuja los estados sobre un mapa de calles o de
satélite, con las cifras de cada estado al hacer clic.

## Usage

``` r
mapa_agua(
  est,
  valor = "inseguridad",
  titulo = NULL,
  subtitulo = NULL,
  fuente = NULL,
  leyenda = "Hogares con inseguridad hídrica"
)

mapa_brecha(est, titulo = NULL, subtitulo = NULL, fuente = NULL)

mapa_interactivo(
  est,
  valor = "inseguridad",
  leyenda = "Hogares con inseguridad hídrica"
)
```

## Arguments

- est:

  Resultado de
  [`estimar_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/estimar_agua.md)
  por estado, o cualquier data frame con `cve_ent` o `nombre_estado` y
  proporciones de 0 a 1.

- valor:

  Columna a mapear.

- titulo, subtitulo, fuente:

  Textos del mapa.

- leyenda:

  Título de la leyenda.

## Value

`mapa_agua()` y `mapa_brecha()` devuelven un `ggplot`.
`mapa_interactivo()` devuelve un mapa `leaflet`, cuyo fondo necesita
internet.

## Details

En `mapa_brecha()` las clases son tercios de los 32 estados: comparan
estados entre sí. No son umbrales, y un estado cerca de un límite podría
cambiar de clase con otra muestra.

## Examples

``` r
# Cifras inventadas
est <- data.frame(cve_ent = estados_mx$cve_ent, inseguridad = seq(.05, .36, length.out = 32))
mapa_agua(est, titulo = "Ejemplo con datos inventados")
```
