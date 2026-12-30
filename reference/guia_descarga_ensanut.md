# Dónde descargar la ENSANUT

Explica cómo bajar los microdatos del sitio oficial.

## Usage

``` r
guia_descarga_ensanut()
```

## Value

Nada, de forma invisible.

## Examples

``` r
guia_descarga_ensanut()
#> 
#> ── Cómo descargar la ENSANUT (INSP) ──
#> 
#> 1. Entra a <https://ensanut.insp.mx/> y elige la encuesta y el año.
#> 2. En Descargas, baja la base de Hogar y su catálogo. Ahí vienen las 12
#> preguntas sobre agua.
#> 3. No abras ni guardes el CSV en Excel: puede quitarle el punto decimal al
#> ponderador.
#> 4. Léela con `leer_ensanut_agua("tu_archivo.csv", anio = 2021)`.
#> O deja que lo haga el paquete ensanutMX: `ensanutMX::leer_ensanut(2022)`.
#> Respeta las condiciones de uso del INSP y no publiques los microdatos.
```
