# hwiseMX

[English](https://miguelmarrios.github.io/hwiseMX/README.md) \| Español

[![R-CMD-check](https://github.com/MiguelMarRios/hwiseMX/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/MiguelMarRios/hwiseMX/actions/workflows/R-CMD-check.yaml)

Mide la inseguridad hídrica de los hogares con encuestas.

Las escalas HWISE preguntan qué pasa en casa cuando falta el agua: si
hubo que cambiar planes, si no alcanzó para lavarse las manos, si
alguien se fue a dormir con sed. Calcularlas parece fácil, pero cada
encuesta guarda las respuestas con otros códigos, los factores de
expansión se dañan al importar archivos y las claves de estado pierden
sus ceros. `hwiseMX` hace esas partes por ti y te avisa de lo que
encuentra.

Es un paquete independiente: no es una herramienta oficial de la red
HWISE. Si usas la escala, cita también a sus autores.

## Instalación

``` r

# install.packages("pak")
pak::pak("MiguelMarRios/hwiseMX")
```

## Así funciona

El paquete trae `hogares_ejemplo`, datos **inventados** con la forma de
la base de Hogar de la ENSANUT 2021. Las respuestas vienen de 1 (nunca)
a 5 (siempre):

``` r

library(hwiseMX)

codigos <- c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3)
preguntas <- setNames(consultar_claves_ensanut(2021)$clave, items_hwise()$item)

hogares <- calcular_hwise(hogares_ejemplo, preguntas, codigos = codigos)
#> ℹ HWISE-12: 417 de 2,304 hogares (18.1%) con inseguridad hídrica, con puntaje
#>   de 12 o más.
#> ✔ Columnas agregadas: hwise12_puntaje, hwise12_inseguro y hwise12_respondidas.
hogares <- calcular_hwise(hogares, preguntas, version = "4", codigos = codigos)
#> ℹ HWISE-4: 431 de 2,304 hogares (18.7%) con inseguridad hídrica, con puntaje de
#>   4 o más.
#> ✔ Columnas agregadas: hwise4_puntaje, hwise4_inseguro y hwise4_respondidas.
```

¿Qué tanto coinciden la HWISE-12 y la HWISE-4?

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

### Tener tubería no es tener agua

[`brecha_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/brecha_agua.md)
cruza la experiencia de los hogares con la cobertura de agua entubada,
con el diseño de la encuesta:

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

Con la ENSANUT real, sin ponderar, 89 de cada 100 hogares con
inseguridad hídrica tenían tubería.

### Por estado, con su precisión

``` r

hogares <- cbind(hogares, territorio_desde_upm(hogares$upm, mensajes = FALSE))
por_estado <- estimar_agua(hogares, "hwise12_inseguro", por = "cve_ent", upm = "upm",
                           estrato = "estrato", ponderador = "ponde_f")
mapa_agua(por_estado, titulo = "Inseguridad hídrica por estado (datos inventados)")
```

![](reference/figures/README-mapa-1.png)

Los estados rayados tienen estimaciones poco precisas.
[`mapa_brecha()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md)
cruza el mapa con las viviendas sin agua entubada del Censo 2020, y
[`mapa_interactivo()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md)
lo pone sobre un mapa de calles.

## Con la ENSANUT real

``` r

guia_descarga_ensanut()

hogares <- leer_ensanut_agua("hogar_2021.csv", anio = 2021, ponderador = "ponde_f", upm = "upm")
hogares <- calcular_hwise(hogares, items_ensanut())
```

[`leer_ensanut_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/leer_ensanut_agua.md)
lee todo como texto, renombra las 12 preguntas, las califica y revisa el
factor de expansión. Si un factor perdió el punto decimal, lo dice.

## Funciones

| Para | Usa |
|----|----|
| Calcular las escalas | [`calcular_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/calcular_hwise.md), [`comparar_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/comparar_hwise.md), [`items_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/items_hwise.md) |
| Leer la ENSANUT | [`leer_ensanut_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/leer_ensanut_agua.md), [`consultar_claves_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/consultar_claves_ensanut.md), [`guia_descarga_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/guia_descarga_ensanut.md) |
| Revisar datos | [`revisar_ponderador()`](https://miguelmarrios.github.io/hwiseMX/reference/revisar_ponderador.md), [`territorio_desde_upm()`](https://miguelmarrios.github.io/hwiseMX/reference/territorio_desde_upm.md) |
| Estimar | [`estimar_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/estimar_agua.md), [`brecha_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/brecha_agua.md) |
| Mapear | [`mapa_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md), [`mapa_brecha()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md), [`mapa_interactivo()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md) |

## Advertencias

- **Los cortes son provisionales.** El 12 de la HWISE-12 y el 4 de la
  HWISE-4 vienen de los artículos originales. Con la ENSANUT 2021,
  Huffman y Nájera (2024) encontraron que un corte de 6 clasifica mejor,
  y propusieron una versión de cinco preguntas: `version = "5"`.
- **Las claves de 2022 a 2024 no están verificadas del todo.**
  [`consultar_claves_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/consultar_claves_ensanut.md)
  dice cuáles sí.
- **No hay mapas por municipio** a propósito: la ENSANUT no los
  representa.

## Fuentes

Young et al. (2019)
[doi:10.1136/bmjgh-2019-001750](https://doi.org/10.1136/bmjgh-2019-001750)
y (2021)
[doi:10.4269/ajtmh.20-0417](https://doi.org/10.4269/ajtmh.20-0417);
Huffman y Nájera (2024)
[doi:10.21149/14735](https://doi.org/10.21149/14735). Límites estatales
del INEGI por medio de [mxmaps](https://github.com/diegovalle/mxmaps),
países vecinos de Natural Earth y cobertura de agua del CONAPO (2020).
Claves y nombres con
[territorioMX](https://github.com/MiguelMarRios/territorioMX).

Paquete escrito con ayuda de Claude, un modelo de IA de Anthropic; el
autor revisó el código y los resultados.

## Cómo citar

``` r

citation("hwiseMX")
```

## Crédito

Hecho por Miguel Ángel Martínez Ríos ([ORCID
0000-0002-6101-4663](https://orcid.org/0000-0002-6101-4663)).

- **Puedes usarlo, adaptarlo y compartirlo**, también en trabajo pagado,
  con la licencia
  [AGPL-3](https://miguelmarrios.github.io/hwiseMX/LICENSE.md): conserva
  el crédito del autor y, si distribuyes una herramienta hecha con este
  código o la ofreces por internet, publica su código con la misma
  licencia.
- **Productos cerrados:** si no quieres publicar tu código, escribe a
  <p42538@correo.uia.mx> para acordar una licencia comercial.
- **Los nombres y los logos** no van incluidos en la licencia: no los
  uses para tu propio producto ni para sugerir respaldo.
- **Los datos** son de las instituciones que los produjeron. Dales
  crédito también.

Si lo usas en un artículo, reporte, mapa, clase o nota, cítalo así:

> Martínez Ríos, M. Á. (2026). *hwiseMX: Mide la inseguridad hídrica de
> los hogares con las escalas HWISE y encuestas mexicanas* (versión
> 0.4.2). <https://github.com/MiguelMarRios/hwiseMX>

Cita también a la institución que produjo los datos.
