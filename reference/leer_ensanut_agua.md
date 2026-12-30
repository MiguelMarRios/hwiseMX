# Leer la base de Hogar de la ENSANUT

Lee un archivo de Hogar bajado del sitio oficial, renombra las preguntas
HWISE y las califica de 0 a 3. El paquete no incluye ni descarga
microdatos: ver
[`guia_descarga_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/guia_descarga_ensanut.md).

## Usage

``` r
leer_ensanut_agua(
  ruta,
  anio,
  ponderador = NULL,
  upm = NULL,
  codigos = c(`1` = 0, `2` = 1, `3` = 2, `4` = 3, `5` = 3),
  codigos_faltantes = c(88, 99),
  decimal = c(".", ","),
  codificacion = "UTF-8",
  mensajes = TRUE
)

items_ensanut()
```

## Arguments

- ruta:

  Ruta del archivo: `.csv`, `.dta`, `.sav` o `.rds`.

- anio:

  Año de la encuesta, de 2021 a 2025.

- ponderador, upm:

  Nombres opcionales de las columnas con el factor de expansión y la
  UPM. Si se dan, se revisan con
  [`revisar_ponderador()`](https://miguelmarrios.github.io/hwiseMX/reference/revisar_ponderador.md).

- codigos:

  Vector numérico con nombres: los nombres son los valores en tus datos
  y los valores son los puntajes. Por omisión espera preguntas ya
  calificadas de 0 a 3.

- codigos_faltantes:

  Valores que significan "no sabe" o "no contestó", como 8 o 9.

- decimal:

  Separador decimal del CSV, `"."` o `","`.

- codificacion:

  Codificación del CSV, como `"UTF-8"` o `"latin1"`.

- mensajes:

  Si es `TRUE`, resume el resultado.

## Value

El data frame, con nombres de columna en minúsculas, una columna `anio`
y las 12 preguntas como `hwise_preocupacion`, `hwise_interrupcion`,
etcétera, calificadas de 0 a 3. Después usa
`calcular_hwise(x, items_ensanut())`.

## Details

Los CSV se leen como texto, así las claves conservan sus ceros iniciales
y no se adivina nada. Sólo las preguntas y el ponderador se vuelven
números. Si un número no se puede leer con el separador decimal
indicado, la función se detiene en lugar de quitar el separador, que es
como los factores terminan multiplicados por 10 o por 1,000.

Los `codigos` por omisión son nunca = 1, rara vez = 2, a veces = 3,
frecuentemente = 4 y siempre = 5, iguales de 2021 a 2025. Los códigos 88
("no aplica") y 99 ("no sabe") dejan al hogar sin puntaje, como hace el
INSP.

El paquete ensanutMX descarga la base y hace todo esto con
`leer_ensanut()` y `agregar_hwise()`.

## Examples

``` r
# Un archivo pequeño con respuestas inventadas
f <- tempfile(fileext = ".csv")
x <- as.data.frame(matrix(c(1, 3, 5), 3, 12))
names(x) <- consultar_claves_ensanut(2021)$clave
x$ponde_f <- c(1250.4, 980.2, 1101.7)
write.csv(x, f, row.names = FALSE)

hogares <- leer_ensanut_agua(f, 2021, ponderador = "ponde_f")
#> ✔ Leí 3 hogares de la ENSANUT 2021 y califiqué las 12 preguntas de 0 a 3.
#> ℹ 3 casos, suman 3,332. Efecto de Kish: 1.01, equivalente a 3 casos.
#> ✔ No se encontró nada raro.
calcular_hwise(hogares, items_ensanut())
#> ℹ HWISE-12: 2 de 3 hogares (66.7%) con inseguridad hídrica, con puntaje de 12 o
#>   más.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.
#>   hwise_preocupacion hwise_interrupcion hwise_ropa hwise_planes hwise_comida
#> 1                  0                  0          0            0            0
#> 2                  2                  2          2            2            2
#> 3                  3                  3          3            3            3
#>   hwise_manos hwise_cuerpo hwise_beber hwise_enojo hwise_dormir hwise_sin_agua
#> 1           0            0           0           0            0              0
#> 2           2            2           2           2            2              2
#> 3           3            3           3           3            3              3
#>   hwise_verguenza ponde_f anio hwise12_puntaje hwise12_inseguro
#> 1               0  1250.4 2021               0            FALSE
#> 2               2   980.2 2021              24             TRUE
#> 3               3  1101.7 2021              36             TRUE
#>   hwise12_respondidas
#> 1                  12
#> 2                  12
#> 3                  12
```
