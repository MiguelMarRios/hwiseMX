#' Claves de las preguntas HWISE en la ENSANUT
#'
#' Nombre de columna de las 12 preguntas HWISE en cada ronda de la ENSANUT
#' Continua y cómo se verificó cada una.
#'
#' Las claves de los cinco años se leyeron en el diccionario que el INSP publica
#' con cada base. En 2020 esas mismas claves son de inseguridad alimentaria.
#' La pregunta 11 cambió: en 2021 decía "agua no potable" y desde 2022, "NO
#' hubo agua apta".
#'
#' @param anio Año o años opcionales, de 2021 a 2025.
#' @return Un data frame con `anio`, `cuestionario`, `item` (nombres de
#'   [items_hwise()]), `clave`, `verificada` y `fuente`.
#' @references Huffman C, Nájera H (2024). \doi{10.21149/14735}, cuadro I.
#' @examples
#' consultar_claves_ensanut(2021)
#' @export
consultar_claves_ensanut <- function(anio = NULL) {
  item <- items_hwise()$item
  d <- do.call(rbind, lapply(2021:2025, function(a) data.frame(
    anio = a, cuestionario = "Hogar", item = item, clave = sprintf("h08%02d", seq_along(item)),
    verificada = TRUE, fuente = paste("Diccionario de la base de Hogar, ENSANUT", a))))
  if (!is.null(anio)) {
    revisar_anio(anio, varios = TRUE)
    d <- d[d$anio %in% anio, ]
  }
  row.names(d) <- NULL
  d
}

revisar_anio <- function(anio, varios = FALSE) {
  if (!is.numeric(anio) || anyNA(anio) || !length(anio) || (!varios && length(anio) != 1))
    cli::cli_abort("{.arg anio} debe ser un a\u00f1o, como 2021.")
  fuera <- setdiff(anio, 2021:2025)
  if (length(fuera)) {
    txt <- y_lista(fuera)
    cli::cli_abort(c("No hay claves revisadas para {txt}.",
                     "i" = "Renombra las preguntas t\u00fa y usa {.fn calcular_hwise}."))
  }
}

#' Leer la base de Hogar de la ENSANUT
#'
#' Lee un archivo de Hogar bajado del sitio oficial, renombra las preguntas
#' HWISE y las califica de 0 a 3. El paquete no incluye ni descarga
#' microdatos: ver [guia_descarga_ensanut()].
#'
#' Los CSV se leen como texto, así las claves conservan sus ceros iniciales y
#' no se adivina nada. Sólo las preguntas y el ponderador se vuelven números.
#' Si un número no se puede leer con el separador decimal indicado, la función
#' se detiene en lugar de quitar el separador, que es como los factores terminan
#' multiplicados por 10 o por 1,000.
#'
#' Los `codigos` por omisión son nunca = 1, rara vez = 2, a veces = 3,
#' frecuentemente = 4 y siempre = 5, iguales de 2021 a 2025. Los códigos 88
#' ("no aplica") y 99 ("no sabe") dejan al hogar sin puntaje, como hace el INSP.
#'
#' El paquete ensanutMX descarga la base y hace todo esto con
#' `leer_ensanut()` y `agregar_hwise()`.
#'
#' @param ruta Ruta del archivo: `.csv`, `.dta`, `.sav` o `.rds`.
#' @param anio Año de la encuesta, de 2021 a 2025.
#' @param ponderador,upm Nombres opcionales de las columnas con el factor de
#'   expansión y la UPM. Si se dan, se revisan con [revisar_ponderador()].
#' @param decimal Separador decimal del CSV, `"."` o `","`.
#' @param codificacion Codificación del CSV, como `"UTF-8"` o `"latin1"`.
#' @inheritParams calcular_hwise
#' @return El data frame, con nombres de columna en minúsculas, una columna
#'   `anio` y las 12 preguntas como `hwise_preocupacion`, `hwise_interrupcion`,
#'   etcétera, calificadas de 0 a 3. Después usa
#'   `calcular_hwise(x, items_ensanut())`.
#' @examples
#' # Un archivo pequeño con respuestas inventadas
#' f <- tempfile(fileext = ".csv")
#' x <- as.data.frame(matrix(c(1, 3, 5), 3, 12))
#' names(x) <- consultar_claves_ensanut(2021)$clave
#' x$ponde_f <- c(1250.4, 980.2, 1101.7)
#' write.csv(x, f, row.names = FALSE)
#'
#' hogares <- leer_ensanut_agua(f, 2021, ponderador = "ponde_f")
#' calcular_hwise(hogares, items_ensanut())
#' @export
leer_ensanut_agua <- function(ruta, anio, ponderador = NULL, upm = NULL,
                              codigos = c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3),
                              codigos_faltantes = c(88, 99), decimal = c(".", ","), codificacion = "UTF-8",
                              mensajes = TRUE) {
  revisar_anio(anio); revisar_codigos(codigos)
  decimal <- match.arg(decimal)
  if (!is.character(ruta) || length(ruta) != 1 || !file.exists(ruta))
    cli::cli_abort(c("No encuentro el archivo {.file {ruta}}.", "i" = "Ver {.fn guia_descarga_ensanut}."))
  ext <- tolower(tools::file_ext(ruta))
  if (ext %in% c("dta", "sav")) necesita("haven")
  d <- switch(ext, csv = leer_csv_texto(ruta, codificacion), dta = haven::read_dta(ruta),
              sav = haven::read_sav(ruta), rds = readRDS(ruta),
              cli::cli_abort("Usa un archivo {.file .csv}, {.file .dta}, {.file .sav} o {.file .rds}."))
  d <- as.data.frame(d, stringsAsFactors = FALSE)
  names(d) <- tolower(trimws(names(d)))
  if (anyDuplicated(names(d))) cli::cli_abort("Columna repetida: {.field {names(d)[duplicated(names(d))][1]}}.")
  clave <- consultar_claves_ensanut(anio)
  ausentes <- setdiff(clave$clave, names(d))
  if (length(ausentes))
    { txt <- y_lista(ausentes); cli::cli_abort(c("El archivo no trae estas preguntas HWISE de {anio}: {txt}.",
                     "i" = "Revisa que sea la base de Hogar.")) }
  nuevas <- unname(items_ensanut())
  if (any(nuevas %in% names(d))) cli::cli_abort("El archivo ya trae columnas llamadas hwise_*.")
  for (i in seq_len(nrow(clave))) {
    d[[clave$clave[i]]] <- recodificar(d[[clave$clave[i]]], codigos, codigos_faltantes, clave$clave[i])
    names(d)[names(d) == clave$clave[i]] <- nuevas[i]
  }
  d$anio <- as.integer(anio)
  avisar(mensajes, "v" = "Le\u00ed {num(nrow(d))} hogares de la ENSANUT {anio} y califiqu\u00e9 las 12 preguntas de 0 a 3.")
  if (!is.null(ponderador)) {
    ponderador <- tolower(ponderador); if (!is.null(upm)) upm <- tolower(upm)
    perdidas <- setdiff(c(ponderador, upm), names(d))
    if (length(perdidas)) { txt <- y_lista(perdidas); cli::cli_abort("Estas columnas no est\u00e1n en el archivo: {txt}.") }
    d[[ponderador]] <- a_numero(d[[ponderador]], decimal, ponderador)
    revisar_ponderador(d[[ponderador]], if (!is.null(upm)) d[[upm]], mensajes = mensajes)
  }
  d
}

#' @rdname leer_ensanut_agua
#' @export
items_ensanut <- function() {
  item <- items_hwise()$item
  stats::setNames(paste0("hwise_", item), item)
}

leer_csv_texto <- function(ruta, codificacion) {
  con <- file(ruta, encoding = codificacion); on.exit(close(con))
  primera <- sub("^\ufeff", "", readLines(con, n = 1, warn = FALSE))
  if (!length(primera)) cli::cli_abort("El archivo est\u00e1 vac\u00edo.")
  n <- vapply(c(",", ";", "\t"), function(s) lengths(regmatches(primera, gregexpr(s, primera, fixed = TRUE))), 1L)
  d <- utils::read.table(ruta, header = TRUE, sep = names(n)[which.max(n)], quote = "\"", comment.char = "",
                         colClasses = "character", check.names = FALSE, fileEncoding = codificacion,
                         na.strings = c("", "NA"), strip.white = TRUE)
  names(d) <- gsub("^\ufeff|\"", "", names(d))
  d
}

a_numero <- function(x, decimal, columna) {
  if (is.numeric(x)) return(as.numeric(x))
  x <- trimws(as.character(x))
  ok <- is.na(x) | grepl(paste0("^-?[0-9]+(", if (decimal == ".") "\\." else ",", "[0-9]+)?$"), x)
  if (any(!ok)) {
    ej <- x[!ok][1]
    cli::cli_abort(c("La columna {.field {columna}} tiene n\u00fameros que no usan {.val {decimal}} como decimal, como {.val {ej}}.",
                     "i" = "Cambia {.arg decimal} o revisa el archivo."))
  }
  as.numeric(sub(",", ".", x, fixed = TRUE))
}

#' Dónde descargar la ENSANUT
#'
#' Explica cómo bajar los microdatos del sitio oficial.
#' @return Nada, de forma invisible.
#' @examples
#' guia_descarga_ensanut()
#' @export
guia_descarga_ensanut <- function() {
  cli::cli_h2("C\u00f3mo descargar la ENSANUT (INSP)")
  cli::cli_ol(c("Entra a {.url https://ensanut.insp.mx/} y elige la encuesta y el a\u00f1o.",
                "En Descargas, baja la base de Hogar y su cat\u00e1logo. Ah\u00ed vienen las 12 preguntas sobre agua.",
                "No abras ni guardes el CSV en Excel: puede quitarle el punto decimal al ponderador.",
                "L\u00e9ela con {.code leer_ensanut_agua(\"tu_archivo.csv\", anio = 2021)}."))
  cli::cli_text("O deja que lo haga el paquete ensanutMX: {.code ensanutMX::leer_ensanut(2022)}.")
  cli::cli_text("Respeta las condiciones de uso del INSP y no publiques los microdatos.")
  invisible(NULL)
}
