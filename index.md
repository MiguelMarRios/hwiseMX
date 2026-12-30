# hwiseMX

English \|
[Español](https://miguelmarrios.github.io/hwiseMX/README.es.md)

Measures household water insecurity with survey data.

The HWISE scales ask what happens at home when water runs short: whether
plans had to change, whether there was not enough to wash hands, whether
someone went to bed thirsty. Computing them looks easy, but every survey
stores the answers with different codes, weights get damaged when files
are imported and state codes lose their zeros. `hwiseMX` handles those
parts and tells you what it finds.

An independent package: it is not an official tool of the HWISE network.
If you use the scale, cite its authors too.

Function names, messages and documentation are in Spanish.

## Installation

``` r

# install.packages("pak")
pak::pak("MiguelMarRios/hwiseMX")
```

## How it works

The package includes `hogares_ejemplo`, **made-up** data shaped like the
household file of Mexico’s 2021 health survey (ENSANUT). Answers go from
1 (never) to 5 (always):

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

How closely do HWISE-12 and HWISE-4 agree?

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

### Having a pipe is not having water

[`brecha_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/brecha_agua.md)
crosses what households experience with piped water coverage, using the
survey design:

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

In the real ENSANUT, unweighted, 89 of every 100 water-insecure
households had a pipe.

### By state, with precision

``` r

hogares <- cbind(hogares, territorio_desde_upm(hogares$upm, mensajes = FALSE))
por_estado <- estimar_agua(hogares, "hwise12_inseguro", por = "cve_ent", upm = "upm",
                           estrato = "estrato", ponderador = "ponde_f")
mapa_agua(por_estado, titulo = "Inseguridad hídrica por estado (datos inventados)")
```

![](reference/figures/README-mapa-1.png)

Hatched states have imprecise estimates.
[`mapa_brecha()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md)
combines the map with dwellings without piped water in the 2020 Census,
and
[`mapa_interactivo()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md)
places it on a street map.

## With the real ENSANUT

``` r

guia_descarga_ensanut()

hogares <- leer_ensanut_agua("hogar_2021.csv", anio = 2021, ponderador = "ponde_f", upm = "upm")
hogares <- calcular_hwise(hogares, items_ensanut())
```

[`leer_ensanut_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/leer_ensanut_agua.md)
reads everything as text, renames the 12 questions, scores them and
checks the weights. If a weight lost its decimal point, it says so.

## Functions

| To | Use |
|----|----|
| Compute the scales | [`calcular_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/calcular_hwise.md), [`comparar_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/comparar_hwise.md), [`items_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/items_hwise.md) |
| Read ENSANUT | [`leer_ensanut_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/leer_ensanut_agua.md), [`consultar_claves_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/consultar_claves_ensanut.md), [`guia_descarga_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/guia_descarga_ensanut.md) |
| Check data | [`revisar_ponderador()`](https://miguelmarrios.github.io/hwiseMX/reference/revisar_ponderador.md), [`territorio_desde_upm()`](https://miguelmarrios.github.io/hwiseMX/reference/territorio_desde_upm.md) |
| Estimate | [`estimar_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/estimar_agua.md), [`brecha_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/brecha_agua.md) |
| Map | [`mapa_agua()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md), [`mapa_brecha()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md), [`mapa_interactivo()`](https://miguelmarrios.github.io/hwiseMX/reference/mapa_agua.md) |

## Warnings

- **The cutoffs are provisional.** The cutoffs of 12 for HWISE-12 and 4
  for HWISE-4 come from the original papers. With ENSANUT 2021, Huffman
  and Nájera (2024) found that a cutoff of 6 classifies better, and
  proposed a five-question version: `version = "5"`.
- **The 2022 to 2024 question codes are not fully verified.**
  [`consultar_claves_ensanut()`](https://miguelmarrios.github.io/hwiseMX/reference/consultar_claves_ensanut.md)
  says which ones are.
- **There are no municipal maps**, on purpose: ENSANUT does not
  represent municipalities.

## Sources

Young et al. (2019)
[doi:10.1136/bmjgh-2019-001750](https://doi.org/10.1136/bmjgh-2019-001750)
and (2021)
[doi:10.4269/ajtmh.20-0417](https://doi.org/10.4269/ajtmh.20-0417);
Huffman and Nájera (2024)
[doi:10.21149/14735](https://doi.org/10.21149/14735). State boundaries
from INEGI through [mxmaps](https://github.com/diegovalle/mxmaps),
neighboring countries from Natural Earth and water coverage from CONAPO
(2020). Codes and names from
[territorioMX](https://github.com/MiguelMarRios/territorioMX).

Package written with help from Claude, an AI model by Anthropic; the
author reviewed the code and the results.

## Citation

``` r

citation("hwiseMX")
```

## Credit

Created by Miguel Ángel Martínez Ríos ([ORCID
0000-0002-6101-4663](https://orcid.org/0000-0002-6101-4663)).

- **Free to use, adapt and share**, also in paid work, under the
  [AGPL-3](https://miguelmarrios.github.io/hwiseMX/LICENSE.md): keep the
  author’s credit, and if you distribute a tool built on this code, or
  offer it online, publish its source code under the same licence.
- **Closed products:** if you do not want to publish your code, write to
  <p42538@correo.uia.mx> for a commercial licence.
- **Names and logos** are not covered by the licence: do not use them
  for your own product or to suggest endorsement.
- **Data** belong to the institutions that produced them. Credit them
  too.

If you use it in an article, report, map, class or news story, cite it
as:

> Martínez Ríos, M. Á. (2026). *hwiseMX: Mide la inseguridad hídrica de
> los hogares con las escalas HWISE y encuestas mexicanas* (version
> 0.4.2). <https://github.com/MiguelMarRios/hwiseMX>

Cite the institution that produced the data too.
