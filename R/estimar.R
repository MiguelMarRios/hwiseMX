#' Estado y municipio a partir de la UPM
#'
#' En las bases de la ENSANUT revisadas, la unidad primaria de muestreo (UPM)
#' tiene 13 dígitos y empieza con las claves de estado y municipio. Leída como
#' número pierde el cero inicial en los estados 01 a 09, y esos hogares se
#' mudan de estado. Esta función devuelve el cero y revisa cada clave contra el
#' catálogo de [territorioMX::municipios].
#'
#' @param upm Claves de UPM. Es más seguro darlas como texto.
#' @param mensajes Si es `TRUE`, avisa de las claves que no existen.
#' @return Un data frame con `cve_ent`, `nombre_estado`, `cvegeo` y
#'   `nombre_municipio`.
#' @examples
#' territorio_desde_upm(c("0100100013312", "100100013312", "0901500020011"))
#' @export
territorio_desde_upm <- function(upm, mensajes = TRUE) {
  x <- if (is.numeric(upm)) format(upm, scientific = FALSE, trim = TRUE, digits = 15) else trimws(as.character(upm))
  x[is.na(upm)] <- NA
  ok <- is.na(x) | grepl("^[0-9]{12,13}$", x)
  if (any(!ok)) cli::cli_abort("La UPM debe tener 13 d\u00edgitos, o 12 si perdi\u00f3 el cero inicial. Encontr\u00e9: {.val {x[!ok][1]}}.")
  perdio <- !is.na(x) & nchar(x) == 12
  if (any(perdio)) avisar(mensajes, "i" = "Devolv\u00ed el cero inicial a {num(sum(perdio))} UPM.")
  x <- ifelse(perdio, paste0("0", x), x)
  geo <- territorioMX::formatear_cvegeo(substr(x, 1, 5), mensajes = mensajes)
  m <- territorioMX::municipios[match(geo, territorioMX::municipios$cvegeo), ]
  data.frame(cve_ent = m$cve_ent, nombre_estado = m$nombre_estado, cvegeo = m$cvegeo,
             nombre_municipio = m$nombre_municipio, row.names = NULL)
}

as_binary <- function(x, name) {
  if (is.logical(x)) x <- as.integer(x)
  if (!is.numeric(x) || !all(x %in% c(0, 1, NA)))
    cli::cli_abort("{.arg {name}} debe tener s\u00f3lo 0 y 1, o TRUE y FALSE.")
  as.integer(x)
}

agua_design <- function(data, inseguro, tuberia, por, ponderador, upm, estrato) {
  necesita("survey")
  if (!is.data.frame(data)) cli::cli_abort("{.arg datos} debe ser un data frame.")
  lost <- setdiff(c(inseguro, tuberia, por, ponderador, upm, estrato), names(data))
  if (length(lost)) { txt <- y_lista(lost); cli::cli_abort("Estas columnas no est\u00e1n en {.arg datos}: {txt}.") }
  d <- data.frame(.ins = as_binary(data[[inseguro]], "inseguro"), .upm = as.character(data[[upm]]))
  d$.tub <- if (is.null(tuberia)) NA_integer_ else as_binary(data[[tuberia]], "tuberia")
  d$.por <- if (is.null(por)) "total" else as.character(data[[por]])
  d$.w <- if (is.null(ponderador)) 1 else data[[ponderador]]
  if (!is.numeric(d$.w) || anyNA(d$.w) || any(d$.w < 0))
    cli::cli_abort(c("El ponderador debe ser num\u00e9rico, sin vac\u00edos ni negativos.", "i" = "Rev\u00edsalo con {.fn revisar_ponderador}."))
  if (any(is.infinite(d$.w)) || !any(d$.w > 0)) cli::cli_abort("El ponderador no tiene valores utilizables. Rev\u00edsalo con {.fn revisar_ponderador}.")
  if (anyNA(d$.upm) || any(!nzchar(trimws(d$.upm)))) cli::cli_abort("{.arg upm} tiene valores vac\u00edos.")
  # Numérico: survey anterior a 4.4-3 calcula mal los estratos de texto con una sola UPM
  est <- if (is.null(estrato)) rep("1", nrow(d)) else as.character(data[[estrato]])
  if (anyNA(est) || any(!nzchar(trimws(est)))) cli::cli_abort("{.arg estrato} tiene valores vac\u00edos.")
  d <- d[d$.w > 0, , drop = FALSE]; est <- est[if (is.null(ponderador)) TRUE else data[[ponderador]] > 0]
  d$.est <- match(est, unique(est[!is.na(est)]))
  # La misma clave de UPM en dos estratos son dos UPM
  d$.upm <- match(paste(d$.est, d$.upm), unique(paste(d$.est, d$.upm)))
  survey::svydesign(ids = ~.upm, strata = ~.est, weights = ~.w, data = d, nest = TRUE)
}

avisar_sin_dato <- function(des, columna, que, de = TRUE) {
  x <- is.na(des$variables[[columna]]) & de; w <- as.numeric(stats::weights(des, "sampling"))
  if (!any(x)) return(invisible())
  p <- pct(sum(w[x]) / sum(w[rep_len(de, length(x))])); n <- num(sum(x))
  avisar(TRUE, "!" = "{n} hogar{if (sum(x) == 1) '' else 'es'} ({p}) sin dato en {que}: no entra{if (sum(x) == 1) '' else 'n'} al c\u00e1lculo.")
}

prop_ci <- function(p, se) {
  edge <- is.na(p) | p <= 0 | p >= 1 | is.na(se)
  h <- 1.96 * se / (p * (1 - p)); l <- stats::qlogis(p)
  data.frame(li = ifelse(edge, NA, stats::plogis(l - h)), ls = ifelse(edge, NA, stats::plogis(l + h)))
}

#' Inseguridad hídrica por estado, con su precisión
#'
#' Estima la proporción de hogares con inseguridad hídrica en cada área con el
#' diseño de la encuesta (UPM, estratos y factor de expansión) y dice qué tan
#' precisa es cada estimación.
#'
#' La precisión sigue el coeficiente de variación: `"alta"` debajo de 15%,
#' `"moderada"` de 15 a 30%, y `"baja"` de 30% en adelante o cuando el área
#' tiene menos de dos UPM o todos sus hogares contestaron igual: ahí el error
#' queda vacío, porque no se puede medir. La ENSANUT no se diseñó para representar
#' municipios: usa estados o áreas más grandes en `por`.
#'
#' @param datos Un data frame con un hogar por fila.
#' @param inseguro Columna con 1 o `TRUE` para los hogares con inseguridad
#'   hídrica, como `hwise12_inseguro` de [calcular_hwise()].
#' @param por Columna con el área. Con claves de estado de dos dígitos
#'   (`cve_ent`) o nombres de estado, el resultado va directo a [mapa_agua()].
#' @param upm,estrato,ponderador Columnas con la UPM, el estrato y el factor de
#'   expansión. Sin `ponderador`, el resultado describe la muestra, no la
#'   población.
#' @param tuberia Columna opcional con 1 para los hogares con agua entubada.
#'   Agrega `oculta`: la parte de los hogares con inseguridad que sí tienen
#'   tubería.
#' @param mensajes Si es `TRUE`, resume el resultado.
#' @return Un data frame con `n`, `upms`, `inseguridad`, `ee` (error estándar),
#'   `li` y `ls` (intervalo de 95%), `cv` y `precision`, más `oculta` y
#'   `oculta_ee` si se da `tuberia`. Las proporciones van de 0 a 1.
#' @examplesIf requireNamespace("survey", quietly = TRUE)
#' set.seed(1)
#' hogares <- data.frame(cve_ent = rep(c("09", "15"), each = 200), upm = rep(1:40, each = 10),
#'                       entubada = rbinom(400, 1, .9), inseguro = rbinom(400, 1, .25))
#' estimar_agua(hogares, "inseguro", por = "cve_ent", upm = "upm", tuberia = "entubada")
#' @export
estimar_agua <- function(datos, inseguro, por = "cve_ent", upm, estrato = NULL, ponderador = NULL, tuberia = NULL,
                         mensajes = TRUE) {
  des <- agua_design(datos, inseguro, tuberia, por, ponderador, upm, estrato)
  old <- options(survey.lonely.psu = "adjust"); on.exit(options(old))
  if (isTRUE(mensajes)) { avisar_sin_dato(des, ".ins", "la escala"); avisar_sin_dato(des, ".por", por, !is.na(des$variables$.ins)) }
  des <- des[!is.na(des$variables$.ins) & !is.na(des$variables$.por), ]
  if (!nrow(des$variables)) cli::cli_abort("Ning\u00fan hogar tiene dato de inseguridad y de \u00e1rea.")
  v <- des$variables
  a <- survey::svyby(~.ins, ~.por, des, survey::svymean)
  k <- as.character(a$.por)
  r <- data.frame(area = k, n = as.integer(table(v$.por)[k]),
                  upms = as.integer(tapply(v$.upm, v$.por, function(z) length(unique(z)))[k]),
                  inseguridad = a$.ins, ee = a$se)
  # Una UPM, o todos iguales: el error cero no es precisi\u00f3n, es que no se puede medir
  r$ee[r$upms < 2 | r$ee <= 1e-9] <- NA
  r <- cbind(r, prop_ci(r$inseguridad, r$ee))
  r$cv <- ifelse(r$inseguridad > 0, r$ee / r$inseguridad, NA)
  r$precision <- ifelse(is.na(r$cv) | r$cv >= .30, "baja", ifelse(r$cv >= .15, "moderada", "alta"))
  if (!is.null(tuberia)) {
    s <- des[v$.ins == 1 & !is.na(v$.tub), ]
    r$oculta <- r$oculta_ee <- NA_real_
    if (nrow(s$variables)) {
      b <- survey::svyby(~.tub, ~.por, s, survey::svymean)
      i <- match(k, as.character(b$.por)); r$oculta <- b$.tub[i]; r$oculta_ee <- ifelse(b$se[i] <= 1e-9, NA, b$se[i])
    }
    if (isTRUE(mensajes)) avisar_sin_dato(des, ".tub", "la tuber\u00eda", v$.ins == 1)
  }
  names(r)[1] <- por
  row.names(r) <- NULL
  if (isTRUE(mensajes)) {
    txt <- paste0("Estim\u00e9 la inseguridad h\u00eddrica en ", nrow(r), " \u00e1reas con ", num(sum(r$n)), " hogares",
                  if (is.null(ponderador)) ", sin ponderar: describe la muestra, no la poblaci\u00f3n." else ", con el dise\u00f1o de la encuesta.")
    avisar(TRUE, "i" = "{txt}")
    baja <- r[[por]][r$precision == "baja"]
    if (all(territorioMX::es_cve_ent(baja))) baja <- territorioMX::as_nombre_estado(baja)
    if (length(baja)) { b <- y_lista(baja); avisar(TRUE, "!" = "Precisi\u00f3n baja en {length(baja)}: {b}. Usa esas cifras con cuidado.") }
  }
  r
}

#' Hogares con tubería y sin agua segura
#'
#' Las estadísticas de cobertura cuentan tubos; las escalas HWISE preguntan qué
#' pasa en casa. Esta función cruza las dos y dice qué parte de los hogares con
#' inseguridad hídrica no aparece en la cobertura porque ya tiene tubería.
#'
#' @inheritParams estimar_agua
#' @param tuberia Columna con 1 para los hogares con agua entubada.
#' @return Un objeto `brecha_agua`: una lista con `grupos` (las cuatro
#'   combinaciones, con error estándar), `oculta` (parte de los hogares con
#'   inseguridad que tienen tubería, con su intervalo), `riesgo` (inseguridad con
#'   y sin tubería), `n` y `ponderado`.
#' @examplesIf requireNamespace("survey", quietly = TRUE)
#' set.seed(1)
#' hogares <- data.frame(upm = rep(1:40, each = 10), entubada = rbinom(400, 1, .9),
#'                       inseguro = rbinom(400, 1, .25))
#' brecha_agua(hogares, "inseguro", "entubada", upm = "upm")
#' @export
brecha_agua <- function(datos, inseguro, tuberia, upm, estrato = NULL, ponderador = NULL) {
  des <- agua_design(datos, inseguro, tuberia, NULL, ponderador, upm, estrato)
  old <- options(survey.lonely.psu = "adjust"); on.exit(options(old))
  avisar_sin_dato(des, ".ins", "la escala"); avisar_sin_dato(des, ".tub", "la tuber\u00eda", !is.na(des$variables$.ins))
  des <- des[!is.na(des$variables$.ins) & !is.na(des$variables$.tub), ]
  if (!any(des$variables$.ins == 1)) cli::cli_abort("No hay hogares con inseguridad h\u00eddrica en {.arg datos}.")
  g <- c("Con tuber\u00eda y segura", "Con tuber\u00eda e insegura", "Sin tuber\u00eda y segura", "Sin tuber\u00eda e insegura")
  des$variables$.g <- factor(g[1 + des$variables$.ins + 2 * (1 - des$variables$.tub)], g)
  m <- survey::svymean(~.g, des)
  o <- survey::svymean(~.tub, des[des$variables$.ins == 1, ])
  r <- survey::svyby(~.ins, ~.tub, des, survey::svymean)
  se <- function(x) as.numeric(sqrt(diag(as.matrix(stats::vcov(x)))))
  structure(list(
    grupos = data.frame(grupo = g, proporcion = as.numeric(stats::coef(m)), ee = se(m)),
    oculta = cbind(proporcion = as.numeric(stats::coef(o)), ee = se(o), prop_ci(as.numeric(stats::coef(o)), se(o))),
    riesgo = data.frame(tuberia = r$.tub == 1, inseguridad = r$.ins, ee = r$se),
    n = nrow(des$variables), ponderado = !is.null(ponderador)), class = "brecha_agua")
}

#' @export
print.brecha_agua <- function(x, ...) {
  p <- function(z) sprintf("%.1f%%", 100 * z)
  cat("De cada 100 hogares con inseguridad h\u00eddrica, ", round(100 * x$oculta$proporcion),
      " s\u00ed tienen tuber\u00eda (IC 95%: ", p(x$oculta$li), " a ", p(x$oculta$ls), ").\n\n", sep = "")
  for (i in 1:4) cat("  ", formatC(p(x$grupos$proporcion[i]), width = 6), "  ", x$grupos$grupo[i], "\n", sep = "")
  cat("\n", format(x$n, big.mark = ","), " hogares. ",
      if (x$ponderado) "Resultados ponderados.\n" else "Sin ponderar: describe la muestra, no al pa\u00eds.\n", sep = "")
  invisible(x)
}
