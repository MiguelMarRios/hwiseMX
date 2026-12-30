# Revisar el factor de expansión antes de usarlo

Busca problemas que no dan error en R pero cambian todas las
estimaciones: puntos decimales perdidos, ceros, vacíos y totales que no
cuadran con la población.

## Usage

``` r
revisar_ponderador(
  ponderador,
  upm = NULL,
  poblacion = NULL,
  tolerancia = 0.05,
  mensajes = TRUE
)
```

## Arguments

- ponderador:

  Vector numérico con los factores.

- upm:

  Vector opcional con la UPM de cada fila.

- poblacion:

  Total opcional al que deberían sumar los factores.

- tolerancia:

  Diferencia relativa aceptada respecto a `poblacion`.

- mensajes:

  Si es `TRUE`, imprime el resumen.

## Value

De forma invisible, una lista con `n`, `suma`, `efecto_diseno` (efecto
aproximado de Kish por factores desiguales), `n_efectivo`, `razon`
(mayor entre menor), `sospechosos` (filas lejos de la mediana de su UPM)
y `problemas`, vacío si no se encontró nada.

## Details

Un factor que perdió el punto decimal al importar el archivo queda 10,
100 o más veces más grande. Como se pierden también los ceros finales,
el factor de error cambia de fila en fila y no se arregla dividiendo
entre una constante. Los hogares de la misma unidad primaria de muestreo
(UPM) suelen tener factores parecidos: con `upm`, la función marca los
que son más de 7 veces mayores o menores que la mediana de su UPM. Es
una señal de alerta, no una prueba, porque un sobremuestreo legítimo
también la produce.

## References

Kish L (1992). Weighting for unequal Pi. Journal of Official Statistics,
8(2), 183-200.

## Examples

``` r
bien <- c(1250.4, 1180.2, 1310.7, 980.5, 1020.9, 995.1)
upm <- rep(1:2, each = 3)
revisar_ponderador(bien, upm)
#> ℹ 6 casos, suman 6,738. Efecto de Kish: 1.01, equivalente a 6 casos.
#> ✔ No se encontró nada raro.

# Los mismos factores después de perder el punto decimal
mal <- as.numeric(gsub(".", "", format(bien, trim = TRUE), fixed = TRUE))
mal[2] <- 1180.2
revisar_ponderador(mal, upm, poblacion = sum(bien))
#> ℹ 6 casos, suman 56,756. Efecto de Kish: 1.17, equivalente a 5 casos.
#> ! 1 factores son más de 7 veces mayores o menores que la mediana de su UPM.
#> ! Los factores suman 8.42 veces la población.
```
