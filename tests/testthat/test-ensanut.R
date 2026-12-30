archivo <- function(valores = c(1, 3, 5), ponde = c("1250.4", "980.2", "1101.7"), sep = ",") {
  f <- tempfile(fileext = ".csv")
  x <- as.data.frame(matrix(valores, 3, 12)); names(x) <- toupper(consultar_claves_ensanut(2021)$clave)
  x$ponde_f <- ponde; x$upm <- c("0100100013312", "0100100013312", "0901500020011")
  utils::write.table(x, f, sep = sep, row.names = FALSE, quote = TRUE); f
}
test_that("las claves de 2021 a 2025 están verificadas", {
  k <- consultar_claves_ensanut(2021)
  expect_true(all(k$verificada)); expect_equal(k$clave[1], "h0801")
  expect_true(all(consultar_claves_ensanut()$verificada))
  expect_error(consultar_claves_ensanut(2020), "No hay claves")
  expect_error(consultar_claves_ensanut("2021"), "a\u00f1o")
})
test_that("leer_ensanut_agua renombra y recodifica", {
  d <- leer_ensanut_agua(archivo(), 2021, ponderador = "ponde_f", upm = "upm", mensajes = FALSE)
  expect_equal(d$hwise_preocupacion, c(0, 2, 3))
  expect_equal(d$ponde_f, c(1250.4, 980.2, 1101.7))
  expect_equal(d$upm[1], "0100100013312")
  r <- calcular_hwise(d, items_ensanut(), mensajes = FALSE)
  expect_equal(r$hwise12_puntaje, c(0, 24, 36))
  expect_message(leer_ensanut_agua(archivo(sep = ";"), 2021), "Le\u00ed 3 hogares")
})
test_that("leer_ensanut_agua se detiene ante problemas", {
  expect_error(leer_ensanut_agua("no_existe.csv", 2021), "No encuentro")
  expect_error(leer_ensanut_agua(archivo(ponde = c("1250,4", "1", "2")), 2021, ponderador = "ponde_f"), "decimal")
  expect_error(leer_ensanut_agua(archivo(c(1, 7, 5)), 2021), "sin puntaje")
  d <- leer_ensanut_agua(archivo(c(1, 99, 88)), 2023, mensajes = FALSE)
  expect_equal(is.na(d$hwise_beber), c(FALSE, TRUE, TRUE))
  expect_error(leer_ensanut_agua(archivo(), 2021, ponderador = "nada"), "no est")
  f <- tempfile(fileext = ".txt"); writeLines("a", f)
  expect_error(leer_ensanut_agua(f, 2021), "Usa un archivo")
})
test_that("la guía se imprime", {
  expect_message(guia_descarga_ensanut(), "ensanut.insp.mx")
})
test_that("territorio_desde_upm devuelve el cero y el municipio", {
  r <- territorio_desde_upm(c("0100100013312", "100100013312", "0901500020011"), mensajes = FALSE)
  expect_equal(r$cvegeo, c("01001", "01001", "09015"))
  expect_equal(r$nombre_estado[3], "Ciudad de M\u00e9xico")
  expect_message(territorio_desde_upm("100100013312"), "cero inicial")
  expect_error(territorio_desde_upm("123"), "13 d")
})
