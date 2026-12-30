falsos <- function() {
  set.seed(3)
  data.frame(cve_ent = rep(c("03", "09", "20"), each = 200), upm = rep(1:60, each = 10),
             tub = rbinom(600, 1, .8), ins = rbinom(600, 1, rep(c(.3, .1, .5), each = 200)), w = runif(600, 1, 3))
}
test_that("las estimaciones coinciden con un cálculo directo", {
  skip_if_not_installed("survey")
  d <- falsos(); r <- estimar_agua(d, "ins", upm = "upm", ponderador = "w", tuberia = "tub", mensajes = FALSE)
  for (k in r$cve_ent) {
    z <- d[d$cve_ent == k, ]; i <- r$cve_ent == k
    expect_equal(r$inseguridad[i], weighted.mean(z$ins, z$w))
    expect_equal(r$oculta[i], with(z[z$ins == 1, ], weighted.mean(tub, w)))
  }
  des <- survey::svydesign(ids = ~upm, weights = ~w, data = d)
  expect_equal(r$ee, survey::svyby(~ins, ~cve_ent, des, survey::svymean)$se)
  expect_message(estimar_agua(d, "ins", upm = "upm"), "sin ponderar")
  b <- brecha_agua(d, "ins", "tub", upm = "upm", ponderador = "w")
  expect_equal(sum(b$grupos$proporcion), 1)
  expect_equal(b$oculta$proporcion, with(d[d$ins == 1, ], weighted.mean(tub, w)))
  expect_output(print(b), "De cada 100 hogares")
})
test_that("las entradas malas se detienen", {
  skip_if_not_installed("survey")
  d <- falsos(); d$ins[1] <- 2
  expect_error(estimar_agua(d, "ins", upm = "upm"), "0 y 1")
  expect_error(estimar_agua(falsos(), "nada", upm = "upm"), "no est")
  expect_error(estimar_agua(1:3, "ins", upm = "upm"), "data frame")
  uno <- falsos(); uno$upm[uno$cve_ent == "03"] <- 1
  expect_message(r <- estimar_agua(uno, "ins", upm = "upm"), "Precisi\u00f3n baja")
  expect_equal(r$precision[1], "baja")
  z <- falsos(); z$ins <- 0
  expect_error(brecha_agua(z, "ins", "tub", upm = "upm"), "No hay hogares")
})
test_that("los mapas se dibujan", {
  skip_if_not_installed("ggplot2"); skip_if_not_installed("sf"); skip_if_not_installed("survey")
  est <- estimar_agua(falsos(), "ins", upm = "upm", mensajes = FALSE); est$precision[1] <- "baja"
  f <- tempfile(fileext = ".png")
  expect_no_error(ggplot2::ggsave(f, mapa_agua(est), width = 4, height = 3, dpi = 50))
  expect_no_error(ggplot2::ggsave(f, mapa_brecha(est), width = 4, height = 3, dpi = 50))
  por_nombre <- data.frame(nombre_estado = c("CDMX", "Oaxaca"), inseguridad = c(.1, .3))
  expect_s3_class(mapa_agua(por_nombre), "ggplot")
  expect_error(mapa_agua(data.frame(cve_ent = "40", inseguridad = .1)), "No reconozco")
  expect_error(mapa_agua(data.frame(cve_ent = "09", inseguridad = 2)), "proporciones")
  skip_if_not_installed("leaflet"); expect_s3_class(mapa_interactivo(est), "leaflet")
})
