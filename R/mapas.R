join_states <- function(est, valor) {
  necesita("sf")
  col <- intersect(c("cve_ent", "nombre_estado", "estado", "entidad"), names(est))[1]
  if (!is.data.frame(est) || is.na(col) || !all(valor %in% names(est)))
    cli::cli_abort(c("{.arg est} debe tener una columna de estado ({.field cve_ent} o {.field nombre_estado}) y {.field {valor}}.",
                     "i" = "Ver {.fn estimar_agua}."))
  s <- hwiseMX::estados_mx
  k <- territorioMX::as_cve_ent(est[[col]])
  if (anyNA(k)) { txt <- y_lista(est[[col]][is.na(k)]); cli::cli_abort("No reconozco estos estados: {txt}.") }
  if (anyDuplicated(k)) cli::cli_abort("{.arg est} tiene m\u00e1s de una fila para el mismo estado.")
  i <- match(s$cve_ent, k)
  for (v in setdiff(names(est), c("cve_ent", "nombre_estado", "estado", "entidad", "geometry"))) s[[v]] <- est[[v]][i]
  s
}

hatch <- function(p, gap = 32000) {
  if (!nrow(p)) return(NULL)
  b <- sf::st_bbox(p); h <- b$ymax - b$ymin
  x <- seq(b$xmin - h, b$xmax, by = gap)
  l <- sf::st_sfc(lapply(x, function(z) sf::st_linestring(rbind(c(z, b$ymin), c(z + h, b$ymax)))), crs = sf::st_crs(p))
  r <- suppressWarnings(sf::st_intersection(l, sf::st_union(sf::st_geometry(p))))
  r[sf::st_dimension(r) == 1]
}

base_map <- function(s) {
  crs <- sf::st_crs("+proj=lcc +lat_1=17.5 +lat_2=29.5 +lat_0=12 +lon_0=-102 +x_0=2500000 +y_0=0 +ellps=GRS80 +units=m")
  s <- sf::st_transform(s, crs)
  list(s = s, crs = crs, b = sf::st_bbox(s), fondo = sf::st_transform(hwiseMX::fondo_mx, crs))
}

map_theme <- function(m) {
  mar <- function(x, y, t) {
    q <- sf::st_coordinates(sf::st_transform(sf::st_sfc(sf::st_point(c(x, y)), crs = 4326), m$crs))
    ggplot2::annotate("text", q[1], q[2], label = t, fontface = "italic", size = 2.6, colour = "#5F7C87", lineheight = .9)
  }
  list(mar(-93.3, 24.2, "Golfo de\nM\u00e9xico"), mar(-104.6, 16.2, "Oc\u00e9ano\nPac\u00edfico"),
    ggplot2::coord_sf(crs = m$crs, xlim = m$b[c("xmin", "xmax")] + c(-6e4, 6e4),
                      ylim = m$b[c("ymin", "ymax")] + c(-6e4, 6e4), expand = FALSE, datum = NA),
    ggplot2::theme_void(base_size = 9),
    ggplot2::theme(panel.background = ggplot2::element_rect(fill = "#DCE7EA", colour = NA),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA),
      plot.title = ggplot2::element_text(size = 12, face = "bold", margin = ggplot2::margin(b = 3)),
      plot.subtitle = ggplot2::element_text(size = 9, colour = "#444444", margin = ggplot2::margin(b = 6)),
      plot.caption = ggplot2::element_text(size = 7, colour = "#5A5A5A", hjust = 0, margin = ggplot2::margin(t = 6)),
      plot.title.position = "plot", plot.caption.position = "plot",
      plot.margin = ggplot2::margin(8, 8, 8, 8)))
}

#' Mapas de inseguridad hídrica por estado
#'
#' `mapa_agua()` colorea cada estado según una proporción y raya los estados
#' cuya estimación es poco precisa. `mapa_brecha()` cruza la inseguridad
#' hídrica con la falta de agua entubada de [cobertura_mx].
#' `mapa_interactivo()` dibuja los estados sobre un mapa de calles o de
#' satélite, con las cifras de cada estado al hacer clic.
#'
#' En `mapa_brecha()` las clases son tercios de los 32 estados: comparan
#' estados entre sí. No son umbrales, y un estado cerca de un límite podría
#' cambiar de clase con otra muestra.
#'
#' @param est Resultado de [estimar_agua()] por estado, o cualquier data frame
#'   con `cve_ent` o `nombre_estado` y proporciones de 0 a 1.
#' @param valor Columna a mapear.
#' @param titulo,subtitulo,fuente Textos del mapa.
#' @param leyenda Título de la leyenda.
#' @return `mapa_agua()` y `mapa_brecha()` devuelven un `ggplot`.
#'   `mapa_interactivo()` devuelve un mapa `leaflet`, cuyo fondo necesita
#'   internet.
#' @examplesIf requireNamespace("ggplot2", quietly = TRUE) && requireNamespace("sf", quietly = TRUE)
#' # Cifras inventadas
#' est <- data.frame(cve_ent = estados_mx$cve_ent, inseguridad = seq(.05, .36, length.out = 32))
#' mapa_agua(est, titulo = "Ejemplo con datos inventados")
#' @export
mapa_agua <- function(est, valor = "inseguridad", titulo = NULL, subtitulo = NULL, fuente = NULL,
                      leyenda = "Hogares con inseguridad h\u00eddrica") {
  necesita("ggplot2", "sf")
  s <- join_states(est, valor); v <- s[[valor]]
  if (all(is.na(v)) || any(v < 0 | v > 1, na.rm = TRUE)) cli::cli_abort("{.field {valor}} debe tener proporciones de 0 a 1.")
  br <- pretty(range(v, na.rm = TRUE), 5)
  pal <- grDevices::colorRampPalette(c("#F6E9CF", "#E9B872", "#CF7A3C", "#9C3F23", "#5A1A17"))(length(br) - 1)
  lab <- paste0(round(100 * br[-length(br)], 1), " a ", round(100 * br[-1], 1), "%")
  s$.c <- cut(v, br, lab, include.lowest = TRUE)
  m <- base_map(s)
  low <- if ("precision" %in% names(s)) hatch(m$s[m$s$precision %in% "baja", ])
  if (length(low)) fuente <- paste0("Rayado: estimaci\u00f3n poco precisa (coeficiente de variaci\u00f3n de 30% o m\u00e1s).",
                                    if (!is.null(fuente)) paste0("\n", fuente))
  p <- ggplot2::ggplot() +
    ggplot2::geom_sf(data = m$fondo, fill = "#EFEFEC", colour = "#CFCFCA", linewidth = .2) +
    ggplot2::geom_sf(data = m$s, ggplot2::aes(fill = .data$.c), colour = "white", linewidth = .25, show.legend = TRUE) +
    ggplot2::scale_fill_manual(values = stats::setNames(pal, lab), drop = FALSE, na.value = "#BDBDBD",
                               na.translate = anyNA(v), name = leyenda,
                               labels = function(x) ifelse(is.na(x), "Sin dato", x))
  if (length(low)) p <- p + ggplot2::geom_sf(data = low, colour = "#2B2B2B", linewidth = .22)
  p + map_theme(m) + ggplot2::labs(title = titulo, subtitle = subtitulo, caption = fuente) +
    ggplot2::theme(legend.position = "inside", legend.position.inside = c(.015, .02), legend.justification = c(0, 0),
      legend.title = ggplot2::element_text(size = 8), legend.text = ggplot2::element_text(size = 8),
      legend.key.size = ggplot2::unit(10, "pt"))
}

third <- function(x) {
  r <- rank(x, ties.method = "average", na.last = "keep"); pmin(3, ceiling(3 * r / sum(!is.na(x))))
}

gap_colours <- c("1-1" = "#E6E6E2", "2-1" = "#B3CBD1", "3-1" = "#5F9BAA",
                 "1-2" = "#E5C39A", "2-2" = "#A9A28F", "3-2" = "#5A7F80",
                 "1-3" = "#CC6A2B", "2-3" = "#94572F", "3-3" = "#3B3A36")

#' @rdname mapa_agua
#' @export
mapa_brecha <- function(est, titulo = NULL, subtitulo = NULL, fuente = NULL) {
  necesita("ggplot2", "sf")
  s <- join_states(est, "inseguridad")
  co <- hwiseMX::cobertura_mx
  s$sin_entubada <- vapply(s$cve_ent, function(k) with(co[co$cve_ent == k, ], stats::weighted.mean(sin_agua_entubada, poblacion)), 1)
  s$.k <- paste(third(s$sin_entubada), third(s$inseguridad), sep = "-")
  s$.k[is.na(s$inseguridad)] <- NA
  m <- base_map(s)
  q <- expand.grid(x = 1:3, y = 1:3); q$k <- paste(q$x, q$y, sep = "-")
  key <- ggplot2::ggplot(q, ggplot2::aes(.data$x, .data$y, fill = .data$k)) + ggplot2::geom_tile(colour = "white", linewidth = .6) +
    ggplot2::scale_fill_manual(values = gap_colours, guide = "none") + ggplot2::coord_equal(expand = FALSE) +
    ggplot2::labs(x = "M\u00e1s hogares\nsin tuber\u00eda \u2192", y = "M\u00e1s inseguridad\nh\u00eddrica \u2192") + ggplot2::theme_void() +
    ggplot2::theme(axis.title.x = ggplot2::element_text(size = 8, lineheight = .9, margin = ggplot2::margin(t = 3)),
                   axis.title.y = ggplot2::element_text(size = 8, angle = 90, lineheight = .9, margin = ggplot2::margin(r = 3)))
  w <- m$b$xmax - m$b$xmin
  ggplot2::ggplot() +
    ggplot2::geom_sf(data = m$fondo, fill = "#F4F4F2", colour = "#CFCFCA", linewidth = .2) +
    ggplot2::geom_sf(data = m$s, ggplot2::aes(fill = .data$.k), colour = "white", linewidth = .25) +
    ggplot2::scale_fill_manual(values = gap_colours, na.value = "white", guide = "none") +
    ggplot2::annotation_custom(ggplot2::ggplotGrob(key), m$b$xmin - 2e4, m$b$xmin + .27 * w, m$b$ymin - 2e4, m$b$ymin + .30 * w) +
    map_theme(m) + ggplot2::labs(title = titulo, subtitle = subtitulo, caption = fuente)
}

#' @rdname mapa_agua
#' @export
mapa_interactivo <- function(est, valor = "inseguridad", leyenda = "Hogares con inseguridad h\u00eddrica") {
  necesita("leaflet", "sf")
  s <- join_states(est, valor); v <- s[[valor]]
  pal <- leaflet::colorBin(c("#F6E9CF", "#E9B872", "#CF7A3C", "#9C3F23", "#5A1A17"), v, bins = pretty(range(v, na.rm = TRUE), 5),
                           na.color = "#BDBDBD")
  pc <- function(z) ifelse(is.na(z), "sin dato", sprintf("%.1f%%", 100 * z))
  pop <- paste0("<b>", s$nombre_estado, "</b><br>", leyenda, ": <b>", pc(v), "</b>")
  if (valor == "inseguridad" && all(c("li", "ls") %in% names(s))) pop <- paste0(pop, "<br>Intervalo de 95%: ", pc(s$li), " a ", pc(s$ls))
  if ("oculta" %in% names(s)) pop <- paste0(pop, "<br>De ellos, con tuber\u00eda: ", pc(s$oculta))
  if ("precision" %in% names(s)) pop <- paste0(pop, "<br>Precisi\u00f3n ", s$precision)
  if ("n" %in% names(s)) pop <- paste0(pop, ", ", s$n, " hogares")
  m <- leaflet::leaflet(s, options = leaflet::leafletOptions(minZoom = 4))
  m <- leaflet::addProviderTiles(m, "Esri.WorldGrayCanvas", group = "Mapa claro")
  m <- leaflet::addProviderTiles(m, "OpenStreetMap.Mapnik", group = "Calles")
  m <- leaflet::addProviderTiles(m, "Esri.WorldImagery", group = "Sat\u00e9lite")
  m <- leaflet::addPolygons(m, fillColor = pal(v), fillOpacity = .72, color = "white", weight = 1, label = paste0(s$nombre_estado, ": ", pc(v)),
    popup = pop, highlightOptions = leaflet::highlightOptions(weight = 2.5, color = "#222222", bringToFront = TRUE))
  m <- leaflet::addLegend(m, "bottomleft", pal = pal, values = v, title = leyenda, opacity = .9,
                          labFormat = leaflet::labelFormat(suffix = "%", transform = function(x) 100 * x))
  leaflet::addLayersControl(m, baseGroups = c("Mapa claro", "Calles", "Sat\u00e9lite"))
}
