#' Preguntas de las escalas HWISE
#'
#' Orden, nombre corto y versión de cada pregunta de las escalas de
#' experiencias de inseguridad hídrica en el hogar (HWISE). Usa los nombres
#' cortos en el argumento `items` de [calcular_hwise()]. Las descripciones
#' resumen cada pregunta; no son la redacción de ningún cuestionario.
#'
#' @return Un data frame con una fila por pregunta: `orden`, `item`,
#'   `descripcion` y si forma parte de la HWISE-4 (`hwise4`) y de la versión de
#'   cinco preguntas para México (`hwise5`).
#' @references Young SL, et al. (2019). \doi{10.1136/bmjgh-2019-001750}.
#'   Young SL, et al. (2021). \doi{10.4269/ajtmh.20-0417}.
#'   Huffman C, Nájera H (2024). \doi{10.21149/14735}.
#' @examples
#' items_hwise()
#' @export
items_hwise <- function() {
  item <- c("preocupacion", "interrupcion", "ropa", "planes", "comida", "manos",
            "cuerpo", "beber", "enojo", "dormir", "sin_agua", "verguenza")
  data.frame(
    orden = seq_along(item), item = item,
    descripcion = c("Preocupaci\u00f3n por no tener suficiente agua", "Fuente principal interrumpida o limitada",
                    "No pudo lavar la ropa", "Cambi\u00f3 horarios o planes", "Cambi\u00f3 lo que se com\u00eda",
                    "No pudo lavarse las manos", "No pudo ba\u00f1arse", "No tuvo suficiente agua para beber",
                    "Enojo por la situaci\u00f3n del agua", "Se fue a dormir con sed",
                    "No hubo nada de agua \u00fatil", "Verg\u00fcenza o exclusi\u00f3n"),
    hwise4 = item %in% items_version("4"), hwise5 = item %in% items_version("5"))
}

items_version <- function(version) switch(version,
  "12" = c("preocupacion", "interrupcion", "ropa", "planes", "comida", "manos",
           "cuerpo", "beber", "enojo", "dormir", "sin_agua", "verguenza"),
  "4" = c("preocupacion", "planes", "manos", "beber"),
  "5" = c("ropa", "planes", "comida", "manos", "cuerpo"))

corte_version <- function(version) switch(version, "12" = 12, "4" = 4, "5" = 3)

#' Calcular las escalas HWISE
#'
#' Suma las preguntas (de 0 a 3 cada una), aplica el punto de corte y agrega
#' tres columnas a `datos`: el puntaje, si el hogar tiene inseguridad hídrica y
#' cuántas preguntas contestó. Explica cuántos hogares quedaron en cada grupo.
#'
#' La calificación publicada es nunca = 0, rara vez = 1, a veces = 2, y
#' frecuentemente o siempre = 3. Cada encuesta guarda las respuestas con
#' códigos distintos; `codigos` dice cómo vienen en la tuya. Si aparece un valor
#' que no está en `codigos` ni en `codigos_faltantes`, la función se detiene:
#' sumarlo o tratarlo como vacío sin avisar es como se publican prevalencias
#' equivocadas.
#'
#' Los artículos originales no dicen qué hacer con hogares que dejaron
#' preguntas sin contestar. Por omisión quedan como `NA`. Con
#' `faltantes = "prorratear"`, el puntaje es el promedio de las contestadas por
#' el número de preguntas, para hogares con hasta `max_faltantes` sin
#' respuesta. Es una decisión de quien analiza y hay que reportarla.
#'
#' Los cortes publicados, 12 para la HWISE-12 y 4 para la HWISE-4, son
#' provisionales. Con la ENSANUT 2021, Huffman y Nájera (2024) clasificaron
#' mejor con un corte de 6 para la HWISE-12, y propusieron una versión de cinco
#' preguntas con corte de 3: `version = "5"`. Usa `corte` para aplicar otros.
#'
#' @param datos Un data frame con un hogar por fila.
#' @param items Columnas con las preguntas. Un vector con nombres, como
#'   `c(preocupacion = "p1", planes = "p4")`, con los nombres de
#'   [items_hwise()], o un vector sin nombres en el orden publicado: 12 columnas
#'   para la versión `"12"`, 4 para la `"4"` (preocupación, planes, manos y
#'   beber) y 5 para la `"5"` (ropa, planes, comida, manos y cuerpo). Si las
#'   columnas se llaman como en [items_hwise()], basta con dar todas: cada
#'   versión toma las suyas.
#' @param version `"12"`, `"4"` o `"5"`.
#' @param codigos Vector numérico con nombres: los nombres son los valores en
#'   tus datos y los valores son los puntajes. Por omisión espera preguntas ya
#'   calificadas de 0 a 3.
#' @param codigos_faltantes Valores que significan "no sabe" o "no contestó",
#'   como 8 o 9.
#' @param corte Puntaje mínimo para clasificar al hogar con inseguridad hídrica.
#'   Por omisión, el publicado.
#' @param faltantes `"na"` o `"prorratear"`. Ver Detalles.
#' @param max_faltantes Preguntas sin respuesta que se aceptan al prorratear.
#' @param nombre Prefijo de las columnas nuevas. Por omisión `"hwise12"`,
#'   `"hwise4"` o `"hwise5"`, así puedes calcular varias versiones en la misma
#'   tabla.
#' @param mensajes Si es `TRUE`, resume el resultado.
#'
#' @return `datos` con tres columnas nuevas al final: `{nombre}_puntaje`,
#'   `{nombre}_inseguro` (lógica) y `{nombre}_respondidas`.
#' @references Young SL, et al. (2019). \doi{10.1136/bmjgh-2019-001750}.
#'   Young SL, et al. (2021). \doi{10.4269/ajtmh.20-0417}.
#'   Huffman C, Nájera H (2024). \doi{10.21149/14735}.
#' @seealso [comparar_hwise()] para ver dos versiones lado a lado.
#' @examples
#' hogares <- data.frame(preocupacion = c(0, 3, 1), planes = c(0, 2, NA),
#'                       manos = c(0, 1, 1), beber = c(0, 0, 1))
#' calcular_hwise(hogares, names(hogares), version = "4")
#'
#' # Respuestas de 1 (nunca) a 5 (siempre), con 9 para "no sabe"
#' crudas <- data.frame(p1 = c(1, 5), p2 = c(2, 4), p3 = c(1, 3), p4 = c(9, 2))
#' calcular_hwise(crudas, c(preocupacion = "p1", planes = "p2", manos = "p3", beber = "p4"),
#'                version = "4", codigos = c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3),
#'                codigos_faltantes = 9)
#' @export
calcular_hwise <- function(datos, items, version = c("12", "4", "5"),
                           codigos = c("0" = 0, "1" = 1, "2" = 2, "3" = 3),
                           codigos_faltantes = NULL, corte = NULL,
                           faltantes = c("na", "prorratear"), max_faltantes = 1,
                           nombre = NULL, mensajes = TRUE) {
  version <- match.arg(as.character(version[1]), c("12", "4", "5"))
  faltantes <- match.arg(faltantes)
  if (!is.data.frame(datos)) cli::cli_abort("{.arg datos} debe ser un data frame.")
  items <- ubicar_items(items, version, names(datos))
  revisar_codigos(codigos)
  k <- length(items)
  if (is.null(corte)) corte <- corte_version(version)
  if (!is.numeric(corte) || length(corte) != 1 || is.na(corte) || corte <= 0 || corte > 3 * k)
    cli::cli_abort("{.arg corte} debe ser un n\u00famero mayor que 0 y hasta {3 * k}.")
  if (!is.numeric(max_faltantes) || length(max_faltantes) != 1 || is.na(max_faltantes) ||
      max_faltantes < 0 || max_faltantes >= k)
    cli::cli_abort("{.arg max_faltantes} debe estar entre 0 y {k - 1}.")
  if (is.null(nombre)) nombre <- paste0("hwise", version)

  m <- vapply(items, function(v) recodificar(datos[[v]], codigos, codigos_faltantes, v), numeric(nrow(datos)))
  m <- matrix(m, nrow = nrow(datos), ncol = k)
  respondidas <- rowSums(!is.na(m))
  puntaje <- rowSums(m, na.rm = TRUE)
  permitidas <- if (faltantes == "na") 0 else max_faltantes
  puntaje <- ifelse(k - respondidas <= permitidas, puntaje * k / respondidas, NA_real_)
  inseguro <- puntaje >= corte

  datos[[paste0(nombre, "_puntaje")]] <- puntaje
  datos[[paste0(nombre, "_inseguro")]] <- inseguro
  datos[[paste0(nombre, "_respondidas")]] <- as.integer(respondidas)
  if (isTRUE(mensajes)) {
    n <- sum(!is.na(inseguro)); s <- sum(inseguro, na.rm = TRUE)
    txt <- paste0("HWISE-", version, ": ", num(s), " de ", num(n), " hogares (", pct(s / max(n, 1)),
                  ") con inseguridad h\u00eddrica, con puntaje de ", corte, " o m\u00e1s.")
    avisar(TRUE, "i" = "{txt}")
    if (any(is.na(puntaje))) {
      n0 <- sum(is.na(puntaje)); txt <- paste(num(n0), if (n0 == 1) "hogar sin puntaje" else "hogares sin puntaje", "por preguntas sin respuesta.")
      avisar(TRUE, "!" = "{txt}")
    }
    avisar(TRUE, "v" = "Columnas agregadas: {nombre}_puntaje, {nombre}_inseguro y {nombre}_respondidas.")
    if (faltantes == "prorratear" && any(respondidas < k & !is.na(puntaje))) avisar(TRUE,
      "i" = "Se prorratearon {sum(respondidas < k & !is.na(puntaje))} hogares. Rep\u00f3rtalo en tu m\u00e9todo.")
  }
  datos
}

ubicar_items <- function(items, version, columnas) {
  falta <- items_version(version)
  if (!is.character(items)) cli::cli_abort("{.arg items} debe ser un vector de texto con nombres de columnas.")
  if (is.null(names(items)) && all(items %in% items_version("12"))) names(items) <- items
  if (is.null(names(items))) {
    if (length(items) != length(falta))
      cli::cli_abort("La HWISE-{version} necesita {length(falta)} preguntas y diste {length(items)}.")
    names(items) <- falta
  }
  faltan <- setdiff(falta, names(items))
  if (length(faltan)) { txt <- y_lista(faltan); cli::cli_abort("Faltan preguntas de la HWISE-{version}: {txt}.") }
  if (anyDuplicated(names(items))) cli::cli_abort("{.arg items} nombra dos veces la misma pregunta.")
  items <- items[falta]
  if (anyDuplicated(items)) cli::cli_abort("{.arg items} usa la misma columna para dos preguntas.")
  ausentes <- setdiff(items, columnas)
  if (length(ausentes)) { txt <- y_lista(ausentes); cli::cli_abort("Estas columnas no est\u00e1n en {.arg datos}: {txt}.") }
  items
}

revisar_codigos <- function(codigos) {
  if (!is.numeric(codigos) || is.null(names(codigos)) || any(!nzchar(names(codigos))) || anyNA(codigos) ||
      !all(codigos %in% 0:3))
    cli::cli_abort(c("{.arg codigos} debe ser un vector con nombres y puntajes de 0 a 3.",
                     "i" = 'Por ejemplo: {.code c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3)}.'))
  if (anyDuplicated(names(codigos))) cli::cli_abort("{.arg codigos} repite un valor.")
}

recodificar <- function(x, codigos, codigos_faltantes, columna) {
  if (is.factor(x)) x <- as.character(x)
  x <- trimws(as.character(unclass(x)))
  x[x %in% c("", as.character(codigos_faltantes))] <- NA
  malos <- setdiff(unique(x[!is.na(x)]), names(codigos))
  if (length(malos)) {
    txt <- primeros(malos)
    cli::cli_abort(c("La columna {.field {columna}} tiene valores sin puntaje: {txt}.",
                     "i" = "Agr\u00e9galos a {.arg codigos} o a {.arg codigos_faltantes}."))
  }
  unname(codigos[x])
}

#' Comparar la HWISE-12 y la HWISE-4 en los mismos hogares
#'
#' Calcula las dos versiones y mide qué tanto coinciden. Usa sólo los hogares
#' que contestaron las 12 preguntas, para comparar sobre los mismos casos.
#'
#' @inheritParams calcular_hwise
#' @param ponderador Nombre opcional de la columna con el factor de expansión.
#' @param cortes Cortes de la HWISE-12 y de la HWISE-4.
#' @return Un objeto `comparacion_hwise`: una lista con el número de hogares
#'   (`n`) y de excluidos, la prevalencia de cada versión, la proporción de
#'   hogares clasificados igual (`acuerdo`), la kappa de Cohen, la correlación de
#'   Pearson entre puntajes y la tabla de proporciones. Son estimaciones
#'   puntuales, sin error estándar.
#' @examples
#' set.seed(1)
#' nivel <- rbinom(200, 3, 0.3)
#' hogares <- as.data.frame(replicate(12, pmin(3, pmax(0, nivel + sample(-1:1, 200, TRUE)))))
#' names(hogares) <- items_hwise()$item
#' comparar_hwise(hogares, names(hogares))
#' @export
comparar_hwise <- function(datos, items, codigos = c("0" = 0, "1" = 1, "2" = 2, "3" = 3),
                           codigos_faltantes = NULL, ponderador = NULL, cortes = c(12, 4)) {
  if (!is.numeric(cortes) || length(cortes) != 2) cli::cli_abort("{.arg cortes} debe tener dos n\u00fameros.")
  a <- calcular_hwise(datos, items, "12", codigos, codigos_faltantes, cortes[1], nombre = "a", mensajes = FALSE)
  cuatro <- ubicar_items(items, "12", names(datos))[items_version("4")]
  b <- calcular_hwise(datos, cuatro, "4", codigos, codigos_faltantes, cortes[2], nombre = "b", mensajes = FALSE)
  w <- rep(1, nrow(datos))
  if (!is.null(ponderador)) {
    if (!is.character(ponderador) || length(ponderador) != 1 || !ponderador %in% names(datos))
      cli::cli_abort("{.arg ponderador} debe ser el nombre de una columna de {.arg datos}.")
    w <- datos[[ponderador]]
    if (!is.numeric(w) || anyNA(w) || any(w < 0)) cli::cli_abort("El ponderador debe ser num\u00e9rico, sin vac\u00edos ni negativos.")
  }
  ok <- !is.na(a$a_puntaje) & w > 0
  if (sum(ok) < 2) cli::cli_abort("No hay suficientes hogares con las 12 preguntas contestadas.")
  pa <- a$a_puntaje[ok]; pb <- b$b_puntaje[ok]; ia <- a$a_inseguro[ok]; ib <- b$b_inseguro[ok]
  w <- w[ok] / sum(w[ok]); lev <- c(FALSE, TRUE)
  tab <- stats::xtabs(w ~ hwise12 + hwise4, data.frame(w = w, hwise12 = factor(ia, lev), hwise4 = factor(ib, lev)))
  po <- sum(diag(tab)); pe <- sum(rowSums(tab) * colSums(tab))
  cw <- function(x, y) sum(w * (x - sum(w * x)) * (y - sum(w * y)))
  r <- cw(pa, pb) / sqrt(cw(pa, pa) * cw(pb, pb))
  structure(list(n = sum(ok), excluidos = sum(!ok), prevalencia = c(hwise12 = sum(w[ia]), hwise4 = sum(w[ib])),
                 acuerdo = po, kappa = if (pe < 1) (po - pe) / (1 - pe) else NA_real_,
                 correlacion = if (is.finite(r)) r else NA_real_, tabla = tab,
                 ponderado = !is.null(ponderador), cortes = cortes), class = "comparacion_hwise")
}

#' @export
print.comparacion_hwise <- function(x, ...) {
  cli::cli_h2("HWISE-12 y HWISE-4 en los mismos hogares")
  ex <- if (x$excluidos) paste0(" (", num(x$excluidos), " excluidos por preguntas sin respuesta)") else ""
  txt <- c(paste0(num(x$n), " hogares", ex, ". ", if (x$ponderado) "Ponderado." else "Sin ponderar."),
           paste0("Inseguridad con HWISE-12 (", x$cortes[1], " o m\u00e1s): ", pct(x$prevalencia[[1]])),
           paste0("Inseguridad con HWISE-4 (", x$cortes[2], " o m\u00e1s): ", pct(x$prevalencia[[2]])),
           paste0("Clasificados igual: ", pct(x$acuerdo), ". Kappa: ", sprintf("%.2f", x$kappa),
                  ". Correlaci\u00f3n: ", sprintf("%.2f", x$correlacion), "."))
  for (t in txt) cli::cli_bullets(c("*" = "{t}"))
  invisible(x)
}
