# Genera data/hogares_ejemplo.rda: datos INVENTADOS con la forma de la base de Hogar.
set.seed(2026)
ent <- territorioMX::estados$cve_ent
n_upm <- 6; por_upm <- 12
d <- expand.grid(h = seq_len(por_upm), u = seq_len(n_upm), e = ent, stringsAsFactors = FALSE)
riesgo_ent <- stats::setNames(stats::runif(32, -1.6, -.3), ent)
upm_efecto <- stats::rnorm(32 * n_upm, 0, .5)
primer_mun <- tapply(territorioMX::municipios$cvegeo, territorioMX::municipios$cve_ent, min)
d$upm <- paste0(primer_mun[d$e], sprintf("%08d", (match(d$e, ent) - 1) * n_upm + d$u))
d$estrato <- paste0(d$e, "-", ifelse(d$u <= 3, "urbano", "rural"))
lat <- riesgo_ent[d$e] + upm_efecto[(match(d$e, ent) - 1) * n_upm + d$u] + stats::rnorm(nrow(d), 0, .8)
d$entubada <- stats::rbinom(nrow(d), 1, stats::plogis(3.2 - .9 * (lat + 1)))
lat <- lat + .8 * (1 - d$entubada)
claves <- consultar_claves_ensanut(2021)$clave
peso <- c(1.2, 1.1, .9, 1, .7, .9, .8, .8, 1, .6, .4, .7)
for (j in seq_along(claves)) d[[claves[j]]] <- pmin(5, pmax(1, round(1 + 2.2 * (lat * peso[j] + 0.55) + stats::rnorm(nrow(d), 0, .9))))
d$ponde_f <- round(stats::runif(nrow(d), 400, 3000), 1)
hogares_ejemplo <- data.frame(folio = sprintf("H%05d", seq_len(nrow(d))), upm = d$upm, estrato = d$estrato,
                              ponde_f = d$ponde_f, entubada = d$entubada, d[claves])
save(hogares_ejemplo, file = "data/hogares_ejemplo.rda", compress = "xz")
