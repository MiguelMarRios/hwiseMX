# Preguntas de las escalas HWISE

Orden, nombre corto y versión de cada pregunta de las escalas de
experiencias de inseguridad hídrica en el hogar (HWISE). Usa los nombres
cortos en el argumento `items` de
[`calcular_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/calcular_hwise.md).
Las descripciones resumen cada pregunta; no son la redacción de ningún
cuestionario.

## Usage

``` r
items_hwise()
```

## Value

Un data frame con una fila por pregunta: `orden`, `item`, `descripcion`
y si forma parte de la HWISE-4 (`hwise4`) y de la versión de cinco
preguntas para México (`hwise5`).

## References

Young SL, et al. (2019).
[doi:10.1136/bmjgh-2019-001750](https://doi.org/10.1136/bmjgh-2019-001750)
. Young SL, et al. (2021).
[doi:10.4269/ajtmh.20-0417](https://doi.org/10.4269/ajtmh.20-0417) .
Huffman C, Nájera H (2024).
[doi:10.21149/14735](https://doi.org/10.21149/14735) .

## Examples

``` r
items_hwise()
#>    orden         item                               descripcion hwise4 hwise5
#> 1      1 preocupacion Preocupación por no tener suficiente agua   TRUE  FALSE
#> 2      2 interrupcion  Fuente principal interrumpida o limitada  FALSE  FALSE
#> 3      3         ropa                     No pudo lavar la ropa  FALSE   TRUE
#> 4      4       planes                  Cambió horarios o planes   TRUE   TRUE
#> 5      5       comida                    Cambió lo que se comía  FALSE   TRUE
#> 6      6        manos                 No pudo lavarse las manos   TRUE   TRUE
#> 7      7       cuerpo                           No pudo bañarse  FALSE   TRUE
#> 8      8        beber        No tuvo suficiente agua para beber   TRUE  FALSE
#> 9      9        enojo           Enojo por la situación del agua  FALSE  FALSE
#> 10    10       dormir                   Se fue a dormir con sed  FALSE  FALSE
#> 11    11     sin_agua                 No hubo nada de agua útil  FALSE  FALSE
#> 12    12    verguenza                     Vergüenza o exclusión  FALSE  FALSE
```
