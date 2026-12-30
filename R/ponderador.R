#' Revisar el factor de expansión antes de usarlo
#'
#' Busca problemas que no dan error en R pero cambian todas las estimaciones:
#' puntos decimales perdidos, ceros, vacíos y totales que no cuadran con la
#' población.
#'
#' Un factor que perdió el punto decimal al importar el archivo queda 10, 100 o
#' más veces más grande. Como se pierden también los ceros finales, el factor de
#' error cambia de fila en fila y no se arregla dividiendo entre una constante.
#' Los hogares de la misma unidad primaria de muestreo (UPM) suelen tener
#' factores parecidos: con `upm`, la función marca los que son más de 7 veces
#' mayores o menores que la mediana de su UPM. Es una señal de alerta, no una
#' prueba, porque un sobremuestreo legítimo también la produce.
#'
#' @param ponderador Vector numérico con los factores.
#' @param upm Vector opcional con la UPM de cada fila.
#' @param poblacion Total opcional al que deberían sumar los factores.
#' @param tolerancia Diferencia relativa aceptada respecto a `poblacion`.
#' @param mensajes Si es `TRUE`, imprime el resumen.
#' @return De forma invisible, una lista con `n`, `suma`, `efecto_diseno`
#'   (efecto aproximado de Kish por factores desiguales), `n_efectivo`, `razon`
#'   (mayor entre menor), `sospechosos` (filas lejos de la mediana de su UPM) y
#'   `problemas`, vacío si no se encontró nada.
#' @references Kish L (1992). Weighting for unequal Pi. Journal of Official
#'   Statistics, 8(2), 183-200.
#' @examples
#' bien <- c(1250.4, 1180.2, 1310.7, 980.5, 1020.9, 995.1)
#' upm <- rep(1:2, each = 3)
#' revisar_ponderador(bien, upm)
#'
#' # Los mismos factores después de perder el punto decimal
#' mal <- as.numeric(gsub(".", "", format(bien, trim = TRUE), fixed = TRUE))
#' mal[2] <- 1180.2
#' revisar_ponderador(mal, upm, poblacion = sum(bien))
#' @export
revisar_ponderador <- function(ponderador, upm = NULL, poblacion = NULL, tolerancia = 0.05, mensajes = TRUE) {
  if (!is.numeric(ponderador))
    cli::cli_abort(c("El ponderador debe ser num\u00e9rico.",
                     "i" = "Si se ley\u00f3 como texto, revisa el separador decimal del archivo."))
  if (!is.null(upm) && length(upm) != length(ponderador))
    cli::cli_abort("{.arg upm} y {.arg ponderador} deben tener el mismo largo.")
  w <- as.numeric(ponderador); usa <- is.finite(w) & w > 0
  if (sum(usa) < 2) cli::cli_abort("Hay menos de dos factores positivos.")
  problemas <- character(); agrega <- function(...) problemas <<- c(problemas, paste0(...))
  if (any(!is.finite(w))) agrega(num(sum(!is.finite(w))), " factores vac\u00edos o no finitos.")
  if (any(is.finite(w) & w <= 0)) agrega(num(sum(is.finite(w) & w <= 0)), " factores en cero o negativos.")
  v <- w[usa]; n <- length(v); deff <- n * sum((v / max(v))^2) / sum(v / max(v))^2
  razon <- max(v) / min(v)
  if (razon > 1000) agrega("El factor m\u00e1s grande es ", num(round(razon)), " veces el m\u00e1s chico. Revisa si se perdieron puntos decimales.")
  sospechosos <- integer()
  if (!is.null(upm)) {
    med <- stats::ave(ifelse(usa, w, NA), as.character(upm), FUN = function(z) stats::median(z, na.rm = TRUE))
    r <- w / med
    sospechosos <- which(usa & !is.na(r) & !is.na(upm) & (r > 7 | r < 1 / 7))
    if (length(sospechosos)) agrega(num(length(sospechosos)), " factores son m\u00e1s de 7 veces mayores o menores que la mediana de su UPM.")
  }
  if (!is.null(poblacion)) {
    if (!is.numeric(poblacion) || length(poblacion) != 1 || !is.finite(poblacion) || poblacion <= 0)
      cli::cli_abort("{.arg poblacion} debe ser un n\u00famero positivo.")
    d <- sum(v) / poblacion
    if (abs(d - 1) > tolerancia) agrega("Los factores suman ", format(signif(d, 3), big.mark = ","), " veces la poblaci\u00f3n.")
  }
  r <- list(n = n, suma = sum(v), efecto_diseno = deff, n_efectivo = n / deff, razon = razon,
            sospechosos = sospechosos, problemas = problemas)
  if (isTRUE(mensajes)) {
    txt <- paste0(num(n), " casos, suman ", num(round(sum(v))), ". Efecto de Kish: ", sprintf("%.2f", deff),
                  ", equivalente a ", num(round(n / deff)), " casos.")
    avisar(TRUE, "i" = "{txt}")
    if (length(problemas)) for (p in problemas) avisar(TRUE, "!" = "{p}") else avisar(TRUE, "v" = "No se encontr\u00f3 nada raro.")
  }
  invisible(r)
}
