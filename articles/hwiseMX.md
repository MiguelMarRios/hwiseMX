# De la ENSANUT a un mapa de inseguridad hídrica

Esta guía va de las respuestas de una encuesta a la inseguridad hídrica
por estado. Usa `hogares_ejemplo`, datos **inventados** con la forma de
la ENSANUT 2021: sirven para practicar, no para concluir nada.

``` r

library(hwiseMX)
head(hogares_ejemplo[, 1:6], 3)
#>    folio           upm   estrato ponde_f entubada h0801
#> 1 H00001 0100100000001 01-urbano  1600.7        1     1
#> 2 H00002 0100100000001 01-urbano   665.0        1     4
#> 3 H00003 0100100000001 01-urbano  2013.1        1     1
```

## 1. Revisar el factor de expansión

Al pasar por Excel, algunos factores pierden el punto decimal y un hogar
termina representando a millones. Se revisa antes de calcular nada.

``` r

revisar_ponderador(hogares_ejemplo$ponde_f)
#> ℹ 2,304 casos, suman 3,933,518. Efecto de Kish: 1.20, equivalente a 1,924
#>   casos.
#> ✔ No se encontró nada raro.
```

## 2. Calcular la escala

La HWISE va de “nunca” (0) a “siempre” (3), y cada encuesta usa sus
propios códigos. Hay que decir cuáles:

``` r

codigos <- c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3)
preguntas <- setNames(consultar_claves_ensanut(2021)$clave, items_hwise()$item)
hogares <- calcular_hwise(hogares_ejemplo, preguntas, codigos = codigos)
#> ℹ HWISE-12: 417 de 2,304 hogares (18.1%) con inseguridad hídrica, con puntaje
#>   de 12 o más.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.
```

Si aparece un código que no declaraste, la función se detiene en lugar
de convertirlo en vacío sin avisar.

## 3. ¿Alcanza con cuatro preguntas?

``` r

comparar_hwise(hogares_ejemplo, preguntas, codigos = codigos)
#> 
#> ── HWISE-12 y HWISE-4 en los mismos hogares ──
#> 
#> • 2,304 hogares. Sin ponderar.
#> • Inseguridad con HWISE-12 (12 o más): 18.1%
#> • Inseguridad con HWISE-4 (4 o más): 18.7%
#> • Clasificados igual: 96.4%. Kappa: 0.88. Correlación: 0.97.
```

## 4. Estimar con el diseño de la encuesta

``` r

hogares <- cbind(hogares, territorio_desde_upm(hogares$upm, mensajes = FALSE))
por_estado <- estimar_agua(hogares, "hwise12_inseguro", por = "cve_ent", upm = "upm",
                           estrato = "estrato", ponderador = "ponde_f")
#> ℹ Estimé la inseguridad hídrica en 32 áreas con 2,304 hogares, con el diseño de
#>   la encuesta.
#> ! Precisión baja en 21: Baja California Sur, Coahuila, Colima, Chiapas, Ciudad
#>   de México, Durango, Guanajuato, Guerrero, Hidalgo, México, Michoacán,
#>   Nayarit, Oaxaca, Querétaro, Quintana Roo, San Luis Potosí, Sinaloa, Sonora,
#>   Tamaulipas, Tlaxcala y Zacatecas. Usa esas cifras con cuidado.
head(por_estado)
#>   cve_ent  n upms inseguridad         ee         li        ls        cv
#> 1      01 72    6  0.31826063 0.06885182 0.20040774 0.4651054 0.2163379
#> 2      02 72    6  0.45328062 0.08994270 0.28930008 0.6280680 0.1984261
#> 3      03 72    6  0.13938288 0.06018269 0.05712051 0.3021512 0.4317797
#> 4      04 72    6  0.23185031 0.03480340 0.17066592 0.3068536 0.1501115
#> 5      05 72    6  0.21604792 0.07237271 0.10656103 0.3890434 0.3349845
#> 6      06 72    6  0.05715385 0.02966865 0.02018804 0.1513513 0.5191014
#>   precision
#> 1  moderada
#> 2  moderada
#> 3      baja
#> 4  moderada
#> 5      baja
#> 6      baja
```

La columna `precision` manda: una estimación baja no se publica sin
advertirlo.

## 5. Ver lo que la tubería esconde

``` r

brecha_agua(hogares, "hwise12_inseguro", "entubada", upm = "upm", estrato = "estrato", ponderador = "ponde_f")
#> De cada 100 hogares con inseguridad hídrica, 77 sí tienen tubería (IC 95%: 71.9% a 80.7%).
#> 
#>    80.6%  Con tubería y segura
#>    13.8%  Con tubería e insegura
#>     1.4%  Sin tubería y segura
#>     4.2%  Sin tubería e insegura
#> 
#> 2,304 hogares. Resultados ponderados.
```

## 6. Mapear

``` r

mapa_agua(por_estado, titulo = "Inseguridad hídrica por estado (datos inventados)")
```

![](hwiseMX_files/figure-html/unnamed-chunk-8-1.png)

Los estados rayados son los poco precisos. No hay mapa municipal a
propósito: la ENSANUT no representa a los municipios.

Con los microdatos de verdad cambia sólo el principio:
[`guia_descarga_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/guia_descarga_ensanut.md)
dice dónde bajarlos y
[`leer_ensanut_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/leer_ensanut_agua.md)
los deja listos para el paso 2.
