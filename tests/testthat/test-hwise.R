codigos_15 <- c("1" = 0, "2" = 1, "3" = 2, "4" = 3, "5" = 3)
doce <- function(n = 50, semilla = 1) {
  set.seed(semilla); nivel <- rbinom(n, 3, .3)
  d <- as.data.frame(replicate(12, pmin(3, pmax(0, nivel + sample(-1:1, n, TRUE)))))
  names(d) <- items_hwise()$item; d
}
test_that("el catálogo tiene las 12 preguntas y las versiones", {
  i <- items_hwise()
  expect_equal(nrow(i), 12)
  expect_equal(i$item[i$hwise4], c("preocupacion", "planes", "manos", "beber"))
  expect_equal(i$item[i$hwise5], c("ropa", "planes", "comida", "manos", "cuerpo"))
})
test_that("calcular_hwise suma y clasifica como la escala publicada", {
  d <- data.frame(preocupacion = c(0, 3, 1), planes = c(0, 2, NA), manos = c(0, 1, 1), beber = c(0, 0, 1))
  r <- calcular_hwise(d, names(d), "4", mensajes = FALSE)
  expect_equal(r$hwise4_puntaje, c(0, 6, NA))
  expect_equal(r$hwise4_inseguro, c(FALSE, TRUE, NA))
  expect_equal(r$hwise4_respondidas, c(4L, 4L, 3L))
  expect_equal(names(r)[1:4], names(d))
  p <- calcular_hwise(d, names(d), "4", faltantes = "prorratear", mensajes = FALSE)
  expect_equal(p$hwise4_puntaje[3], 4)
})
test_that("la HWISE-4 usa planes, no interrupción", {
  d <- doce(); d$interrupcion <- 3
  a <- calcular_hwise(d, names(d), "4", mensajes = FALSE)
  expect_equal(a$hwise4_puntaje, d$preocupacion + d$planes + d$manos + d$beber)
})
test_that("la versión de 5 preguntas usa corte de 3", {
  d <- doce()
  r <- calcular_hwise(d, names(d), "5", mensajes = FALSE)
  expect_equal(r$hwise5_inseguro, (d$ropa + d$planes + d$comida + d$manos + d$cuerpo) >= 3)
})
test_that("los códigos se recodifican y los desconocidos detienen", {
  x <- data.frame(p1 = c(1, 5), p2 = c(2, 4), p3 = c(1, 3), p4 = c(9, 2))
  it <- c(preocupacion = "p1", planes = "p2", manos = "p3", beber = "p4")
  r <- calcular_hwise(x, it, "4", codigos_15, 9, mensajes = FALSE)
  expect_equal(r$hwise4_puntaje, c(NA, 3 + 3 + 2 + 1))
  expect_error(calcular_hwise(x, it, "4", codigos_15, mensajes = FALSE), "sin puntaje")
  expect_error(calcular_hwise(x, it, "4", c(a = 5), mensajes = FALSE), "codigos")
})
test_that("los errores de entrada son claros", {
  d <- doce()
  expect_error(calcular_hwise(1:3, "a"), "data frame")
  expect_error(calcular_hwise(d, names(d)[1:3], "4"), "Faltan preguntas")
  expect_error(calcular_hwise(data.frame(a = 1, b = 1), c("a", "b"), "4"), "necesita 4")
  expect_error(calcular_hwise(d, c(preocupacion = "x", planes = "planes", manos = "manos", beber = "beber"), "4"), "no est")
  expect_error(calcular_hwise(d, names(d), "12", corte = 99), "corte")
  expect_error(calcular_hwise(d, names(d), "12", max_faltantes = 20), "max_faltantes")
  expect_error(calcular_hwise(d, c(preocupacion = "ropa", planes = "ropa", manos = "manos", beber = "beber"), "4"), "misma columna")
})
test_that("los mensajes resumen el resultado", {
  d <- doce(); d$ropa[1] <- NA
  expect_message(calcular_hwise(d, names(d)), "hogar sin puntaje")
  expect_message(calcular_hwise(d, names(d), faltantes = "prorratear"), "prorratearon")
  expect_message(calcular_hwise(d, names(d), nombre = "h"), "h_puntaje")
})
test_that("comparar_hwise mide el acuerdo", {
  d <- doce(300)
  r <- comparar_hwise(d, names(d))
  expect_s3_class(r, "comparacion_hwise")
  expect_true(r$acuerdo > .7 && r$acuerdo <= 1)
  expect_equal(sum(r$tabla), 1)
  d$w <- runif(300, 1, 5)
  expect_true(comparar_hwise(d, names(d)[1:12], ponderador = "w")$ponderado)
  expect_message(print(r), "Kappa")
  expect_error(comparar_hwise(d, names(d)[1:12], ponderador = "nada"), "ponderador")
  expect_error(comparar_hwise(d, names(d)[1:12], cortes = 3), "dos")
})
