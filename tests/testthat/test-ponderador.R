test_that("revisar_ponderador encuentra decimales perdidos", {
  bien <- c(1250.4, 1180.2, 1310.7, 980.5, 1020.9, 995.1); upm <- rep(1:2, each = 3)
  expect_length(revisar_ponderador(bien, upm, mensajes = FALSE)$problemas, 0)
  mal <- bien; mal[1] <- 12504
  r <- revisar_ponderador(mal, upm, poblacion = sum(bien), mensajes = FALSE)
  expect_equal(r$sospechosos, 1L)
  expect_length(r$problemas, 2)
  expect_message(revisar_ponderador(mal, upm), "mediana de su UPM")
  expect_message(revisar_ponderador(bien), "nada raro")
})
test_that("revisar_ponderador valida la entrada", {
  expect_error(revisar_ponderador("1"), "num\u00e9rico")
  expect_error(revisar_ponderador(c(1, 2), upm = 1), "largo")
  expect_error(revisar_ponderador(c(0, NA)), "dos factores")
  expect_error(revisar_ponderador(c(1, 2), poblacion = -1), "positivo")
  expect_length(revisar_ponderador(c(1, 2, NA, 0, 1e6), mensajes = FALSE)$problemas, 3)
})
