# Estados de México, países vecinos y cobertura de agua entubada

`estados_mx` trae los 32 estados como polígonos simplificados, para
mapas y no para medir áreas. `fondo_mx` trae los países vecinos.
`cobertura_mx` trae, para los 2,469 municipios en 2020, la población y
el porcentaje de personas en viviendas sin agua entubada y sin drenaje.

## Usage

``` r
estados_mx

fondo_mx

cobertura_mx
```

## Format

`estados_mx` y `fondo_mx` son objetos `sf` en EPSG:4326, con `cve_ent` y
`nombre_estado` en el primero. `cobertura_mx` es un data frame con
`cvegeo`, `cve_ent`, `nombre_estado`, `nombre_municipio`, `poblacion`,
`sin_agua_entubada` y `sin_drenaje`.

An object of class `sf` (inherits from `data.frame`) with 7 rows and 2
columns.

An object of class `data.frame` with 2469 rows and 7 columns.

## Source

Límites del INEGI, por medio del paquete mxmaps. Países vecinos de
Natural Earth. Cobertura del CONAPO, índice de marginación 2020, con
base en el Censo del INEGI.
