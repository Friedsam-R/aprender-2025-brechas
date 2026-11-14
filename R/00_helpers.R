library(dplyr)

preparar_datos <- function(ruta = "data/processed/aprender_2025_mat.rds") {
  datos <- readRDS(ruta)

  cols_des <- grep("^mdesemp_", names(datos), value = TRUE)
  stopifnot(length(cols_des) == 4)
  col_sat <- grep("Satisfactorio", cols_des, value = TRUE)
  col_avz <- grep("Avanzado", cols_des, value = TRUE)

  # Vacios en las cuatro columnas de desempeno, antes de pasarlos a cero
  na_por_col <- vapply(cols_des, \(c) sum(is.na(datos[[c]])), numeric(1))
  filas_con_na <- sum(Reduce(`|`, lapply(cols_des, \(c) is.na(datos[[c]]))))

  # Un casillero vacio en mdesemp_* se interpreta como cero (validado contra cifras oficiales)
  datos <- datos |>
    mutate(across(all_of(cols_des), \(x) coalesce(x, 0))) |>
    mutate(
      n_alumnos = rowSums(pick(all_of(cols_des))),
      n_sat_av = .data[[col_sat]] + .data[[col_avz]],
      estrato2 = if_else(sector == "Privado", "Privado", "Estatal"),
      estrato3 = case_when(
        sector == "Privado" ~ "Privado",
        sector == "Estatal" & ambito == "Rural" ~ "Estatal rural",
        sector == "Estatal" & ambito == "Urbano" ~ "Estatal urbano"
      )
    )

  stopifnot(!anyNA(datos$estrato3), !anyNA(datos$estrato2))

  list(
    datos = datos, cols_des = cols_des, col_sat = col_sat, col_avz = col_avz,
    na_por_col = na_por_col, filas_con_na = filas_con_na
  )
}

etiqueta_jur <- function(x) {
  x <- sub("^Ciudad Autónoma de Buenos Aires$", "CABA", x)
  sub("^Tierra del Fuego.*$", "Tierra del Fuego", x)
}
