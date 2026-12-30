# Inseguridad hídrica por estado, con su precisión

Estima la proporción de hogares con inseguridad hídrica en cada área con
el diseño de la encuesta (UPM, estratos y factor de expansión) y dice
qué tan precisa es cada estimación.

## Usage

``` r
estimar_agua(
  datos,
  inseguro,
  por = "cve_ent",
  upm,
  estrato = NULL,
  ponderador = NULL,
  tuberia = NULL,
  mensajes = TRUE
)
```

## Arguments

- datos:

  Un data frame con un hogar por fila.

- inseguro:

  Columna con 1 o `TRUE` para los hogares con inseguridad hídrica, como
  `hwise12_inseguro` de
  [`calcular_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/calcular_hwise.md).

- por:

  Columna con el área. Con claves de estado de dos dígitos (`cve_ent`) o
  nombres de estado, el resultado va directo a
  [`mapa_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md).

- upm, estrato, ponderador:

  Columnas con la UPM, el estrato y el factor de expansión. Sin
  `ponderador`, el resultado describe la muestra, no la población.

- tuberia:

  Columna opcional con 1 para los hogares con agua entubada. Agrega
  `oculta`: la parte de los hogares con inseguridad que sí tienen
  tubería.

- mensajes:

  Si es `TRUE`, resume el resultado.

## Value

Un data frame con `n`, `upms`, `inseguridad`, `ee` (error estándar),
`li` y `ls` (intervalo de 95%), `cv` y `precision`, más `oculta` y
`oculta_ee` si se da `tuberia`. Las proporciones van de 0 a 1.

## Details

La precisión sigue el coeficiente de variación: `"alta"` debajo de 15%,
`"moderada"` de 15 a 30%, y `"baja"` de 30% en adelante o cuando el área
tiene menos de dos UPM o todos sus hogares contestaron igual: ahí el
error queda vacío, porque no se puede medir. La ENSANUT no se diseñó
para representar municipios: usa estados o áreas más grandes en `por`.

## Examples

``` r
set.seed(1)
hogares <- data.frame(cve_ent = rep(c("09", "15"), each = 200), upm = rep(1:40, each = 10),
                      entubada = rbinom(400, 1, .9), inseguro = rbinom(400, 1, .25))
estimar_agua(hogares, "inseguro", por = "cve_ent", upm = "upm", tuberia = "entubada")
#> ℹ Estimé la inseguridad hídrica en 2 áreas con 400 hogares, sin ponderar:
#>   describe la muestra, no la población.
#>   cve_ent   n upms inseguridad         ee        li        ls         cv
#> 1      09 200   20       0.255 0.03318557 0.1955251 0.3252517 0.13013949
#> 2      15 200   20       0.260 0.02521701 0.2136846 0.3123662 0.09698849
#>   precision  oculta_ee    oculta
#> 1      alta 0.03623400 0.9019608
#> 2      alta 0.05645406 0.8461538
```
