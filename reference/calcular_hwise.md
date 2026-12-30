# Calcular las escalas HWISE

Suma las preguntas (de 0 a 3 cada una), aplica el punto de corte y
agrega tres columnas a `datos`: el puntaje, si el hogar tiene
inseguridad hídrica y cuántas preguntas contestó. Explica cuántos
hogares quedaron en cada grupo.

## Usage

``` r
calcular_hwise(
  datos,
  items,
  version = c("12", "4", "5"),
  codigos = c(`0` = 0, `1` = 1, `2` = 2, `3` = 3),
  codigos_faltantes = NULL,
  corte = NULL,
  faltantes = c("na", "prorratear"),
  max_faltantes = 1,
  nombre = NULL,
  mensajes = TRUE
)
```

## Arguments

- datos:

  Un data frame con un hogar por fila.

- items:

  Columnas con las preguntas. Un vector con nombres, como
  `c(preocupacion = "p1", planes = "p4")`, con los nombres de
  [`items_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/items_hwise.md),
  o un vector sin nombres en el orden publicado: 12 columnas para la
  versión `"12"`, 4 para la `"4"` (preocupación, planes, manos y beber)
  y 5 para la `"5"` (ropa, planes, comida, manos y cuerpo). Si las
  columnas se llaman como en
  [`items_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/items_hwise.md),
  basta con dar todas: cada versión toma las suyas.

- version:

  `"12"`, `"4"` o `"5"`.

- codigos:

  Vector numérico con nombres: los nombres son los valores en tus datos
  y los valores son los puntajes. Por omisión espera preguntas ya
  calificadas de 0 a 3.

- codigos_faltantes:

  Valores que significan "no sabe" o "no contestó", como 8 o 9.

- corte:

  Puntaje mínimo para clasificar al hogar con inseguridad hídrica. Por
  omisión, el publicado.

- faltantes:

  `"na"` o `"prorratear"`. Ver Detalles.

- max_faltantes:

  Preguntas sin respuesta que se aceptan al prorratear.

- nombre:

  Prefijo de las columnas nuevas. Por omisión `"hwise12"`, `"hwise4"` o
  `"hwise5"`, así puedes calcular varias versiones en la misma tabla.

- mensajes:

  Si es `TRUE`, resume el resultado.

## Value

`datos` con tres columnas nuevas al final: `{nombre}_puntaje`,
`{nombre}_inseguro` (lógica) y `{nombre}_respondidas`.

## Details

La calificación publicada es nunca = 0, rara vez = 1, a veces = 2, y
frecuentemente o siempre = 3. Cada encuesta guarda las respuestas con
códigos distintos; `codigos` dice cómo vienen en la tuya. Si aparece un
valor que no está en `codigos` ni en `codigos_faltantes`, la función se
detiene: sumarlo o tratarlo como vacío sin avisar es como se publican
prevalencias equivocadas.

Los artículos originales no dicen qué hacer con hogares que dejaron
preguntas sin contestar. Por omisión quedan como `NA`. Con
`faltantes = "prorratear"`, el puntaje es el promedio de las contestadas
por el número de preguntas, para hogares con hasta `max_faltantes` sin
respuesta. Es una decisión de quien analiza y hay que reportarla.

Los cortes publicados, 12 para la HWISE-12 y 4 para la HWISE-4, son
provisionales. Con la ENSANUT 2021, Huffman y Nájera (2024) clasificaron
mejor con un corte de 6 para la HWISE-12, y propusieron una versión de
cinco preguntas con corte de 3: `version = "5"`. Usa `corte` para
aplicar otros.

## References

Young SL, et al. (2019).
[doi:10.1136/bmjgh-2019-001750](https://doi.org/10.1136/bmjgh-2019-001750)
. Young SL, et al. (2021).
[doi:10.4269/ajtmh.20-0417](https://doi.org/10.4269/ajtmh.20-0417) .
Huffman C, Nájera H (2024).
[doi:10.21149/14735](https://doi.org/10.21149/14735) .

## See also

[`comparar_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/comparar_hwise.md)
para ver dos versiones lado a lado.

## Examples

``` r
hogares <- data.frame(preocupacion = c(0, 3, 1), planes = c(0, 2, NA),
                      manos = c(0, 1, 1), beber = c(0, 0, 1))
calcular_hwise(hogares, names(hogares), version = "4")
#> ℹ HWISE-4: 1 de 2 hogares (50.0%) con inseguridad hídrica, con puntaje de 4 o
#>   más.
#> ! 1 hogar sin puntaje por preguntas sin respuesta.
#> ✔ Columnas agregadas: hwise4_puntaje, hwise4_inseguro y hwise4_respondidas.
#>   preocupacion planes manos beber hwise4_puntaje hwise4_inseguro
#> 1            0      0     0     0              0           FALSE
#> 2            3      2     1     0              6            TRUE
#> 3            1     NA     1     1             NA              NA
#>   hwise4_respondidas
#> 1                  4
#> 2                  4
#> 3                  3

# Respuestas de 1 (nunca) a 5 (siempre), con 9 para "no sabe"
crudas <- data.frame(p1 = c(1, 5), p2 = c(2, 4), p3 = c(1, 3), p4 = c(9, 2))
calcular_hwise(crudas, c(preocupacion = "p1", planes = "p2", manos = "p3", beber = "p4"),
               version = "4", codigos = c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3),
               codigos_faltantes = 9)
#> ℹ HWISE-4: 1 de 1 hogares (100.0%) con inseguridad hídrica, con puntaje de 4 o
#>   más.
#> ! 1 hogar sin puntaje por preguntas sin respuesta.
#> ✔ Columnas agregadas: hwise4_puntaje, hwise4_inseguro y hwise4_respondidas.
#>   p1 p2 p3 p4 hwise4_puntaje hwise4_inseguro hwise4_respondidas
#> 1  1  2  1  9             NA              NA                  3
#> 2  5  4  3  2              9            TRUE                  4
```
