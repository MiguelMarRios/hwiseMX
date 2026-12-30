h <- function() { set.seed(1); data.frame(cve_ent = rep(c("09", "15"), each = 200), est = rep(1:4, each = 100), upm = rep(rep(1:10, each = 10), 4), w = runif(400, 100, 900), ins = rbinom(400, 1, .3)) }
test_that("UPM repetidas entre estratos, vacíos y grupos sin variación", {
  skip_if_not_installed("survey")
  f <- function(d, ...) estimar_agua(d, "ins", upm = "upm", estrato = "est", ponderador = "w", ...)
  expect_equal(f(h(), mensajes = FALSE)$upms, c(20L, 20L))
  y <- h(); y$ins[1:10] <- NA; expect_message(f(y), "10 hogares")
  y <- h(); y$ins[1:200] <- 1; r <- f(y, mensajes = FALSE); expect_true(is.na(r$ee[1])); expect_equal(r$precision[1], "baja")
  y <- h(); y$est[1] <- NA; expect_error(f(y), "estrato")
})
