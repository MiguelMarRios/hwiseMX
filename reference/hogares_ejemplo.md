# Hogares de ejemplo (datos inventados)

2,304 hogares inventados con la forma de la base de Hogar de la ENSANUT
2021: 12 hogares en cada una de 6 UPM por estado, las 12 preguntas HWISE
con las claves `h0801` a `h0812` y códigos de 1 (nunca) a 5 (siempre),
estrato, factor de expansión y si la vivienda tiene agua entubada.
Sirven para probar el paquete; **no describen a ningún hogar real** ni
deben usarse para sacar conclusiones.

## Usage

``` r
hogares_ejemplo
```

## Format

Un data frame con `folio`, `upm` (13 dígitos, como texto), `estrato`,
`ponde_f`, `entubada` (1 = sí) y `h0801` a `h0812`.

## Source

Simulados con `data-raw/hogares_ejemplo.R`.

## Examples

``` r
head(hogares_ejemplo)
#>    folio           upm   estrato ponde_f entubada h0801 h0802 h0803 h0804 h0805
#> 1 H00001 0100100000001 01-urbano  1600.7        1     1     1     3     2     2
#> 2 H00002 0100100000001 01-urbano   665.0        1     4     5     5     4     5
#> 3 H00003 0100100000001 01-urbano  2013.1        1     1     1     1     1     1
#> 4 H00004 0100100000001 01-urbano   845.1        1     3     3     4     2     3
#> 5 H00005 0100100000001 01-urbano   530.9        1     1     2     1     2     1
#> 6 H00006 0100100000001 01-urbano  2380.0        1     1     2     1     2     1
#>   h0806 h0807 h0808 h0809 h0810 h0811 h0812
#> 1     2     1     1     2     2     2     2
#> 2     5     3     5     4     4     3     4
#> 3     1     1     1     1     1     1     2
#> 4     4     3     3     2     2     2     3
#> 5     1     1     1     1     1     1     1
#> 6     2     2     2     1     1     3     1
```
