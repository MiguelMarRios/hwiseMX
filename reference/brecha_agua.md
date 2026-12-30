# Hogares con tubería y sin agua segura

Las estadísticas de cobertura cuentan tubos; las escalas HWISE preguntan
qué pasa en casa. Esta función cruza las dos y dice qué parte de los
hogares con inseguridad hídrica no aparece en la cobertura porque ya
tiene tubería.

## Usage

``` r
brecha_agua(datos, inseguro, tuberia, upm, estrato = NULL, ponderador = NULL)
```

## Arguments

- datos:

  Un data frame con un hogar por fila.

- inseguro:

  Columna con 1 o `TRUE` para los hogares con inseguridad hídrica, como
  `hwise12_inseguro` de
  [`calcular_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/calcular_hwise.md).

- tuberia:

  Columna con 1 para los hogares con agua entubada.

- upm, estrato, ponderador:

  Columnas con la UPM, el estrato y el factor de expansión. Sin
  `ponderador`, el resultado describe la muestra, no la población.

## Value

Un objeto `brecha_agua`: una lista con `grupos` (las cuatro
combinaciones, con error estándar), `oculta` (parte de los hogares con
inseguridad que tienen tubería, con su intervalo), `riesgo` (inseguridad
con y sin tubería), `n` y `ponderado`.

## Examples

``` r
set.seed(1)
hogares <- data.frame(upm = rep(1:40, each = 10), entubada = rbinom(400, 1, .9),
                      inseguro = rbinom(400, 1, .25))
brecha_agua(hogares, "inseguro", "entubada", upm = "upm")
#> De cada 100 hogares con inseguridad hídrica, 87 sí tienen tubería (IC 95%: 79.1% a 92.7%).
#> 
#>    68.0%  Con tubería y segura
#>    22.5%  Con tubería e insegura
#>     6.2%  Sin tubería y segura
#>     3.2%  Sin tubería e insegura
#> 
#> 400 hogares. Sin ponderar: describe la muestra, no al país.
```
