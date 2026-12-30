avisar <- function(mensajes, ...) if (isTRUE(mensajes)) cli::cli_inform(c(...), .envir = parent.frame())

pct <- function(x, d = 1) paste0(formatC(100 * x, format = "f", digits = d), "%")

num <- function(x) formatC(x, format = "d", big.mark = ",")

necesita <- function(...) {
  for (p in c(...)) if (!requireNamespace(p, quietly = TRUE))
    cli::cli_abort("Para usar esta funci\u00f3n instala el paquete {.pkg {p}}.")
}

primeros <- function(x, n = 5) {
  x <- unique(as.character(x))
  txt <- paste(utils::head(x, n), collapse = ", ")
  if (length(x) > n) paste0(txt, "\u2026") else txt
}

y_lista <- function(x) {
  x <- unique(as.character(x))
  if (length(x) < 2) return(x)
  paste(paste(x[-length(x)], collapse = ", "), "y", x[length(x)])
}
