# Estado y municipio a partir de la UPM

En las bases de la ENSANUT revisadas, la unidad primaria de muestreo
(UPM) tiene 13 dígitos y empieza con las claves de estado y municipio.
Leída como número pierde el cero inicial en los estados 01 a 09, y esos
hogares se mudan de estado. Esta función devuelve el cero y revisa cada
clave contra el catálogo de
[territorioMX::municipios](https://rdrr.io/pkg/territorioMX/man/municipios.html).

## Usage

``` r
territorio_desde_upm(upm, mensajes = TRUE)
```

## Arguments

- upm:

  Claves de UPM. Es más seguro darlas como texto.

- mensajes:

  Si es `TRUE`, avisa de las claves que no existen.

## Value

Un data frame con `cve_ent`, `nombre_estado`, `cvegeo` y
`nombre_municipio`.

## Examples

``` r
territorio_desde_upm(c("0100100013312", "100100013312", "0901500020011"))
#> ℹ Devolví el cero inicial a 1 UPM.
#>   cve_ent    nombre_estado cvegeo nombre_municipio
#> 1      01   Aguascalientes  01001   Aguascalientes
#> 2      01   Aguascalientes  01001   Aguascalientes
#> 3      09 Ciudad de México  09015       Cuauhtémoc
```
