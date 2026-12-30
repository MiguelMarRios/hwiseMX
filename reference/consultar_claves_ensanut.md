# Claves de las preguntas HWISE en la ENSANUT

Nombre de columna de las 12 preguntas HWISE en cada ronda de la ENSANUT
Continua y cómo se verificó cada una.

## Usage

``` r
consultar_claves_ensanut(anio = NULL)
```

## Arguments

- anio:

  Año o años opcionales, de 2021 a 2025.

## Value

Un data frame con `anio`, `cuestionario`, `item` (nombres de
[`items_hwise()`](https://miguelmarrios.github.io/hwiseMX/reference/items_hwise.md)),
`clave`, `verificada` y `fuente`.

## Details

Las claves de los cinco años se leyeron en el diccionario que el INSP
publica con cada base. En 2020 esas mismas claves son de inseguridad
alimentaria. La pregunta 11 cambió: en 2021 decía "agua no potable" y
desde 2022, "NO hubo agua apta".

## References

Huffman C, Nájera H (2024).
[doi:10.21149/14735](https://doi.org/10.21149/14735) , cuadro I.

## Examples

``` r
consultar_claves_ensanut(2021)
#>    anio cuestionario         item clave verificada
#> 1  2021        Hogar preocupacion h0801       TRUE
#> 2  2021        Hogar interrupcion h0802       TRUE
#> 3  2021        Hogar         ropa h0803       TRUE
#> 4  2021        Hogar       planes h0804       TRUE
#> 5  2021        Hogar       comida h0805       TRUE
#> 6  2021        Hogar        manos h0806       TRUE
#> 7  2021        Hogar       cuerpo h0807       TRUE
#> 8  2021        Hogar        beber h0808       TRUE
#> 9  2021        Hogar        enojo h0809       TRUE
#> 10 2021        Hogar       dormir h0810       TRUE
#> 11 2021        Hogar     sin_agua h0811       TRUE
#> 12 2021        Hogar    verguenza h0812       TRUE
#>                                           fuente
#> 1  Diccionario de la base de Hogar, ENSANUT 2021
#> 2  Diccionario de la base de Hogar, ENSANUT 2021
#> 3  Diccionario de la base de Hogar, ENSANUT 2021
#> 4  Diccionario de la base de Hogar, ENSANUT 2021
#> 5  Diccionario de la base de Hogar, ENSANUT 2021
#> 6  Diccionario de la base de Hogar, ENSANUT 2021
#> 7  Diccionario de la base de Hogar, ENSANUT 2021
#> 8  Diccionario de la base de Hogar, ENSANUT 2021
#> 9  Diccionario de la base de Hogar, ENSANUT 2021
#> 10 Diccionario de la base de Hogar, ENSANUT 2021
#> 11 Diccionario de la base de Hogar, ENSANUT 2021
#> 12 Diccionario de la base de Hogar, ENSANUT 2021
```
