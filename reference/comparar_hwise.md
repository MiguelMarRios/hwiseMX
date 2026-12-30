# Comparar la HWISE-12 y la HWISE-4 en los mismos hogares

Calcula las dos versiones y mide qué tanto coinciden. Usa sólo los
hogares que contestaron las 12 preguntas, para comparar sobre los mismos
casos.

## Usage

``` r
comparar_hwise(
  datos,
  items,
  codigos = c(`0` = 0, `1` = 1, `2` = 2, `3` = 3),
  codigos_faltantes = NULL,
  ponderador = NULL,
  cortes = c(12, 4)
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

- codigos:

  Vector numérico con nombres: los nombres son los valores en tus datos
  y los valores son los puntajes. Por omisión espera preguntas ya
  calificadas de 0 a 3.

- codigos_faltantes:

  Valores que significan "no sabe" o "no contestó", como 8 o 9.

- ponderador:

  Nombre opcional de la columna con el factor de expansión.

- cortes:

  Cortes de la HWISE-12 y de la HWISE-4.

## Value

Un objeto `comparacion_hwise`: una lista con el número de hogares (`n`)
y de excluidos, la prevalencia de cada versión, la proporción de hogares
clasificados igual (`acuerdo`), la kappa de Cohen, la correlación de
Pearson entre puntajes y la tabla de proporciones. Son estimaciones
puntuales, sin error estándar.

## Examples

``` r
set.seed(1)
nivel <- rbinom(200, 3, 0.3)
hogares <- as.data.frame(replicate(12, pmin(3, pmax(0, nivel + sample(-1:1, 200, TRUE)))))
names(hogares) <- items_hwise()$item
comparar_hwise(hogares, names(hogares))
#> 
#> ── HWISE-12 y HWISE-4 en los mismos hogares ──
#> 
#> • 200 hogares. Sin ponderar.
#> • Inseguridad con HWISE-12 (12 o más): 45.0%
#> • Inseguridad con HWISE-4 (4 o más): 51.0%
#> • Clasificados igual: 83.0%. Kappa: 0.66. Correlación: 0.92.
```
