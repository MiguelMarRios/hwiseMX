# Genera data/*.rda. Ejecutar desde la raiz del paquete.
# Poligonos: INEGI, via mxmaps (Diego Valle-Jones, BSD-3). Fondo: Natural Earth (dominio publico).
# Cobertura: CONAPO, indice de marginacion por municipio 2020, via github.com/dvillasanao/IMM_2010-2020.
args <- commandArgs(TRUE); ext <- if (length(args)) args[1] else Sys.getenv("AGUAMX_EXT")
library(sf); sf_use_s2(FALSE)
e <- new.env()
load(file.path(ext, "IMM_2010-2020/Bases/IMM_2020.RData"), e)
load(file.path(ext, "mxmaps/data/mxstate.topoJSON.RData"), e)
t <- as.data.frame(e$tabla_2020); t <- t[!is.na(t$CVE_MUN), ]
cobertura_mx <- data.frame(cvegeo = t$CVE_MUN, cve_ent = t$CVE_ENT,
  nombre_estado = territorioMX::municipios$nombre_estado[match(t$CVE_MUN, territorioMX::municipios$cvegeo)],
  nombre_municipio = territorioMX::municipios$nombre_municipio[match(t$CVE_MUN, territorioMX::municipios$cvegeo)],
  poblacion = t$POB_TOT, sin_agua_entubada = round(t$OVSAE, 3), sin_drenaje = round(t$OVSDE, 3))
m <- e$mxstate.topoJSON; st_crs(m) <- 4326
m <- m[order(m$id), ]; k <- m$id
# Une a 0.001 grados, sin huecos diminutos
limpia <- function(g) {
  p <- st_cast(st_sfc(g), "POLYGON")
  area <- function(r) abs(sum(r[-nrow(r), 1] * r[-1, 2] - r[-1, 1] * r[-nrow(r), 2])) / 2
  q <- lapply(p, function(x) Filter(function(r) area(r) > 5e-4, unclass(x)))
  st_multipolygon(Filter(length, q))
}
g <- st_sfc(lapply(st_geometry(m), limpia), crs = 4326)
g <- st_make_valid(st_set_precision(g, 1000))
corto <- c("Aguascalientes","Baja California","Baja California Sur","Campeche","Coahuila","Colima","Chiapas","Chihuahua",
 "Ciudad de M\u00e9xico","Durango","Guanajuato","Guerrero","Hidalgo","Jalisco","M\u00e9xico","Michoac\u00e1n","Morelos","Nayarit",
 "Nuevo Le\u00f3n","Oaxaca","Puebla","Quer\u00e9taro","Quintana Roo","San Luis Potos\u00ed","Sinaloa","Sonora","Tabasco",
 "Tamaulipas","Tlaxcala","Veracruz","Yucat\u00e1n","Zacatecas")
estados_mx <- st_sf(cve_ent = k, nombre_estado = territorioMX::estados$nombre_estado[match(k, territorioMX::estados$cve_ent)], geometry = g)
w <- rnaturalearth::ne_countries(scale = 50, returnclass = "sf")
w <- w[w$iso_a3 %in% c("USA","GTM","BLZ","HND","SLV","NIC","CUB"), ]
w <- st_crop(st_make_valid(w), st_bbox(c(xmin=-125, ymin=9, xmax=-80, ymax=38), crs = 4326))
fondo_mx <- st_sf(pais = w$name_es, geometry = st_geometry(w))
stopifnot(nrow(estados_mx) == 32, nrow(cobertura_mx) == 2469)
save(cobertura_mx, file = "data/cobertura_mx.rda", compress = "xz")
save(estados_mx, file = "data/estados_mx.rda", compress = "xz")
save(fondo_mx, file = "data/fondo_mx.rda", compress = "xz")
