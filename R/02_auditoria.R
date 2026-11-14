stopifnot(l10n_info()$`UTF-8`)

source("R/00_helpers.R")
library(readr)

prep <- preparar_datos()
datos <- prep$datos
col_sat <- prep$col_sat
col_avz <- prep$col_avz
na_por_col <- prep$na_por_col
filas_con_na <- prep$filas_con_na

pct_global <- function(df) 100 * sum(df$n_sat_av) / sum(df$n_alumnos)
pct_de <- function(j) pct_global(filter(datos, jurisdiccion == j))
pct_sector <- function(s) pct_global(filter(datos, sector == s))

jurisdicciones_control <- c(
  "Ciudad Autónoma de Buenos Aires", "Córdoba", "Formosa", "Misiones", "La Pampa"
)
stopifnot(all(jurisdicciones_control %in% datos$jurisdiccion))

control <- function(id, descripcion, esperado, obtenido, tol) {
  tibble(
    control = id, descripcion = descripcion, esperado = esperado,
    obtenido = round(obtenido, 3), diferencia = round(obtenido - esperado, 3),
    tolerancia = tol,
    resultado = if_else(abs(obtenido - esperado) <= tol, "OK", "FALLA")
  )
}

total_alumnos <- sum(datos$n_alumnos)

# B2: la suma de los tres estratos de cada jurisdiccion debe igualar su total
suma_estratos <- datos |>
  summarise(n_estratos = sum(n_alumnos), .by = c(jurisdiccion, estrato3)) |>
  summarise(n_estratos = sum(n_estratos), .by = jurisdiccion)
total_jur <- datos |> summarise(n_total = sum(n_alumnos), .by = jurisdiccion)
dif_b2 <- left_join(suma_estratos, total_jur, by = "jurisdiccion") |>
  summarise(max_dif = max(abs(n_estratos - n_total))) |>
  pull(max_dif)

duplicados <- sum(duplicated(datos[c("jurisdiccion", "departamento", "sector", "ambito")]))

tabla <- bind_rows(
  control("A1", "% satisfactorio + avanzado, nacional", 55.0, pct_global(datos), 0.1),
  control("A2a", "% satisfactorio, nacional", 39.9, 100 * sum(datos[[col_sat]]) / total_alumnos, 0.1),
  control("A2b", "% avanzado, nacional", 15.1, 100 * sum(datos[[col_avz]]) / total_alumnos, 0.1),
  control("A3a", "CABA", 74.5, pct_de("Ciudad Autónoma de Buenos Aires"), 0.1),
  control("A3b", "Córdoba", 64.3, pct_de("Córdoba"), 0.1),
  control("A4a", "Formosa", 57.3, pct_de("Formosa"), 0.1),
  control("A4b", "Misiones", 46.5, pct_de("Misiones"), 0.1),
  control("A5a", "Sector estatal", 48.5, pct_sector("Estatal"), 0.1),
  control("A5b", "Sector privado", 72.7, pct_sector("Privado"), 0.1),
  control("B1", "Total de alumnos ponderados", 752018, total_alumnos, 1),
  control("B2", "Suma de estratos igual al total de cada jurisdiccion (max dif.)", 0, dif_b2, 1e-6),
  control("B3", "Filas duplicadas en la clave jurisdiccion-departamento-sector-ambito", 0, duplicados, 0)
)

informativos <- tibble(
  control = c("I1", "I2", "I3", "I4", "I5"),
  descripcion = c(
    "Filas con departamento Enmascarado",
    "Celdas con n_alumnos < 30",
    "Celdas con n_alumnos = 0",
    "Filas con algun vacio en las columnas mdesemp_*",
    "La Pampa (publicado 57,5 redondeado a un decimal; ver nota)"
  ),
  esperado = c(62, 82, 2, NA, 57.5),
  obtenido = c(
    sum(datos$departamento == "Enmascarado"),
    sum(datos$n_alumnos < 30),
    sum(datos$n_alumnos == 0),
    filas_con_na,
    round(pct_de("La Pampa"), 3)
  ),
  diferencia = c(NA, NA, NA, NA, round(pct_de("La Pampa") - 57.5, 3)),
  tolerancia = NA_real_,
  resultado = "INFO"
)

auditoria <- bind_rows(tabla, informativos)

dir.create("output/tablas", showWarnings = FALSE, recursive = TRUE)
write_csv(auditoria, "output/tablas/auditoria.csv")
print(as.data.frame(auditoria), row.names = FALSE)
cat("\nVacios por columna de desempeno:\n")
print(na_por_col)

writeLines(capture.output(sessionInfo()), "output/sessioninfo_02.txt")

fallas <- filter(tabla, resultado == "FALLA")
if (nrow(fallas) > 0) {
  print(as.data.frame(fallas), row.names = FALSE)
  stop("Hay controles que fallan: no continuar a la fase 3.")
}
cat("\nFase 2: todos los controles A y B en OK\n")
