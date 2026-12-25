# Diseño del proyecto 1

**Brechas por sector y ámbito en Matemática de 6° grado (Aprender 2025): ¿cambia el ranking provincial si todas las provincias tuvieran la misma composición?**

Estado: v0.3 (14 de noviembre de 2026). Las fases 1 a 5 se ejecutaron en R 4.3.3 (readr 2.1.5, dplyr 1.1.4, tidyr 1.3.1, ggplot2 3.4.4) y las tablas se contrastaron con un cálculo independiente en Python. La fase 6 (publicación) no se ejecutó.

Convención: **[V]** verificado, **[S]** supuesto, **[P]** pendiente.

---

## 1. Pregunta y alcance

**Pregunta.** ¿Cuánto del desempeño de cada provincia se relaciona con cuántos alumnos van a escuelas estatales urbanas, estatales rurales y privadas? Si todas las provincias tuvieran la misma composición, ¿cambia el ranking?

**Es descriptivo.** Estandarizar por composición no aísla un efecto de gestión ni de política. Solo muestra cuánto del ranking observado se explica por la mezcla de sectores y ámbitos.

**Fuera de alcance:**

- NSE como ajuste (no hay tabla cruzada de desempeño por NSE en esta base).
- Series temporales (la comparabilidad entre ediciones no está verificada).
- Cualquier dato del Relevamiento Anual.
- Juicios sobre la gestión o la calidad de datos de una provincia.

## 2. Reglas fijadas antes de calcular la estandarización

Nota: cuando se fijaron, ya se conocían el desempeño observado por jurisdicción y los resultados de la auditoría. Lo que todavía no se había calculado era la estandarización ni sus sensibilidades.

1. **Método:** estandarización directa. Para cada provincia p, el desempeño estandarizado es la suma, sobre los estratos h, de `w_h × p_ph`, donde `p_ph` es el % satisfactorio o avanzado de la provincia p en el estrato h y `w_h` es la proporción nacional de alumnos en ese estrato.
2. **Pesos estándar:** composición nacional de 2025: estatal rural 9,0%, estatal urbano 64,1%, privado 26,9% [V].
3. **Estratificación principal:** **2 estratos** (estatal y privado), válida para las 24 jurisdicciones. En todas hay al menos 613 alumnos privados y 2.372 estatales [V].
4. **Estratificación secundaria:** **3 estratos** (estatal rural, estatal urbano, privado), solo para las provincias con al menos 500 alumnos en cada estrato. Quedan afuera CABA (0 en estatal rural), Santa Cruz (93) y Tierra del Fuego (5) [V].
5. **Sin intervalos de muestreo:** la base ya viene agregada y ponderada. Por eso no se interpretan diferencias de posición entre provincias separadas por menos de 1 punto porcentual. Es un criterio práctico fijado antes de calcular la estandarización, no un criterio estadístico.
6. **Todo lo corrido se reporta,** incluido lo que no cambia el ranking. Un resultado nulo se publica igual.
7. **El lenguaje** del informe es descriptivo ("el ranking cambia de la posición X a la Y"), nunca valorativo ("la provincia rinde mejor de lo esperado").

## 3. Datos

| Archivo | Nombre en el proyecto | Dimensión |
|---|---|---|
| `2025 Base APRENDER - Censal - Primaria 6 grado - Agregada - Desempeños de Matematica(in).csv` | `aprender_2025_mat.csv` | 1.191 × 361 [V] |

- Fuente: datos abiertos de la Subsecretaría de Información y Evaluación Educativa (Secretaría de Educación). Ver https://www.argentina.gob.ar/educacion/evaluacion-e-informacion-educativa
- Formato: `;` como separador, `,` como decimal, UTF-8 con BOM; los casilleros vacíos contienen un espacio [V].
- Cada fila es una combinación de jurisdicción, departamento, sector y ámbito, con conteos ponderados [V].
- `sector` toma los valores Estatal y Privado; `ambito`, Rural y Urbano [V].
- Total ponderado: 752.018 alumnos [V].

## 4. Variables

| Variable | Fórmula | Estado |
|---|---|---|
| `n_alumnos` | suma de las cuatro columnas `mdesemp_*` | [V] |
| `pct_sat_av` | (`mdesemp_Satisfactorio` + `mdesemp_Avanzado`) / `n_alumnos` | [V] |
| `estrato2` | Estatal o Privado | [V] |
| `estrato3` | Estatal rural, Estatal urbano o Privado | [V] |

En Aprender, un casillero vacío se interpreta como cero, porque los totales reproducen las cifras oficiales [V].

## 5. Auditoría previa

| # | Control | Criterio |
|---|---|---|
| A1 | % satisfactorio + avanzado nacional | 55,0% |
| A2 | Satisfactorio / avanzado | 39,9% / 15,1% |
| A3 | CABA, Córdoba | 74,5% / 64,3% |
| A4 | Formosa, Misiones | 57,3% / 46,5% |
| A5 | Estatal / privado | 48,5% / 72,7% |
| B1 | Total ponderado | 752.018 |
| B2 | Suma de alumnos de los tres estratos por provincia | igual a la suma de la provincia |
| B3 | Filas con `n_alumnos` = 0 o con vacíos en `mdesemp_*` | listar |

Estado: A1 a A5 y B1 coinciden en las pruebas de Python [V]. La Pampa da 57,4% contra 57,5% publicado, sin causa conocida [P]. Tolerancia: ±0,1 punto, con la diferencia documentada.

## 6. Análisis

**6.1 Brechas descriptivas.** Por provincia: diferencia privado menos estatal en puntos porcentuales; diferencia urbano menos rural dentro del sector estatal (solo las 21 provincias con estrato suficiente).

**6.2 Estandarización.** Ranking observado frente a ranking estandarizado con 2 estratos. Tabla con posición observada, posición estandarizada y cambio. Correlación de Spearman entre ambos rankings.

**6.3 Sensibilidad (todas se reportan).**

1. Estandarización con 3 estratos, en las 21 provincias elegibles.
2. Pesos de referencia alternativos: pesos iguales para los estratos, o la composición de la jurisdicción de referencia (Buenos Aires, la de más alumnos; criterio fijado antes de calcular la estandarización).
3. Excluir CABA (única jurisdicción sin ruralidad estatal) del ranking.

**6.4 Casos puntuales.** Se describe cómo cambia la posición de Formosa, Córdoba y CABA. Sin interpretaciones sobre causas.

## 7. Limitaciones

1. Estandarización por sector y ámbito, no por NSE: quedan diferencias de contexto sin ajustar.
2. Sin intervalos de muestreo; los rankings cercanos no son distinguibles.
3. Los pesos estándar son de 2025 y dependen de la composición nacional de ese año.
4. Un estrato chico (estatal rural en varias provincias) da porcentajes ruidosos; por eso la estratificación principal es de 2 estratos.
5. Los ponderadores ya vienen aplicados y no se leyó el documento que explica qué representan [P].
6. Es una foto de 2025: no dice nada sobre evolución.
7. **Neuquén:** según notas de prensa sobre Aprender 2025, no alcanzó el umbral mínimo de participación y no tiene resultados publicados en los informes; esto no se verificó en el documento oficial. Sus datos figuran en el archivo y se incluyen en este ejercicio. Un cálculo aparte (no incluido en los scripts) muestra que excluirla cambia el porcentaje nacional de 55,0% a 55,1% y la correlación entre rankings de 0,951 a 0,946, con ningún cambio de más de un puesto en el ranking observado.

## 8. Registro de supuestos

| ID | Supuesto | Test | Si falla | Carga | Estado |
|---|---|---|---|---|---|
| S1 | Vacío = 0 en Aprender | Totales vs. cifras oficiales | n/a | Alta | Confirmado a nivel nacional y en las provincias chequeadas |
| S2 | Los ponderadores ya corrigen lo necesario | Documento metodológico de Aprender 2025 | Declararlo como limitación | Media | Pendiente |
| S3 | La clasificación de sector y ámbito es la del RA | Documento metodológico | Declararlo | Baja | Pendiente |

Con un solo supuesto de carga alta ya confirmado y ninguno pendiente, este proyecto puede publicarse como **análisis** y no solo como ejercicio.

## 9. Estructura del repositorio

```
aprender-2025-brechas/
├── README.md
├── .gitignore
├── data/raw/            (ignorada por git)
├── docs/diseno_proyecto_1.md
├── R/
│   ├── 00_helpers.R
│   ├── 01_carga.R
│   ├── 02_auditoria.R
│   ├── 03_indicadores.R   (incluye las dos figuras descriptivas)
│   └── 04_estandarizacion.R
├── output/
└── reports/informe.qmd
```

## 10. Hoja de ruta (10 al 23 de noviembre)

| Fase | Contenido | Terminada cuando |
|---|---|---|
| 0 | Repo, `.gitignore`, README esqueleto | Primer commit sin datos en `git status` |
| 1 | Carga | 1.191 × 361 |
| 2 | Auditoría | Controles A y B resueltos |
| 3 | Indicadores y descriptivo | Tablas y figuras guardadas |
| 4 | Estandarización y sensibilidad | Todo lo de 6.2 y 6.3 reportado |
| 5 | Informe Quarto y README final | Renderiza sin errores y declara limitaciones |
| 6 | Publicación | Repo público y post de LinkedIn |

Semana 1 (10 al 16): fases 0 a 3. Semana 2 (17 al 23): fases 4 a 6.

## 11. Estado de ejecución (fases 1 a 4)

- **Carga:** 1.191 × 361, cero problemas de parseo [V].
- **Auditoría:** los controles A1 a A5, B1, B2 y B3 dan OK. Las nueve cifras oficiales quedan a menos de 0,05 puntos, es decir, dentro del redondeo a un decimal [V].
- **La Pampa:** 57,417% contra 57,5% publicado; sigue sin explicación y se trata como información, no como falla [P].
- **Vacíos en las columnas de desempeño:** 38 filas tienen algún vacío (17, 12, 8 y 21 en cada columna). Se tratan como cero; los totales reproducen las cifras oficiales [V].
- **Pesos estándar (3 estratos):** estatal urbano 0,6408; privado 0,2693; estatal rural 0,0900. Con 2 estratos: estatal 0,7307; privado 0,2693 [V].
- **Elegibilidad para 3 estratos:** no elegibles CABA (0 alumnos en estatal rural), Santa Cruz (93) y Tierra del Fuego (5); elegibles las otras 21 [V].
- **Brecha privado menos estatal:** entre 14,2 y 30,0 puntos según la jurisdicción [V].
- **Brecha urbano menos rural, dentro del sector estatal (21 jurisdicciones):** va de -18,9 a +7,3 puntos. En 16 de las 21 jurisdicciones las escuelas estatales rurales tienen un porcentaje mayor que las urbanas; a nivel nacional, 50,9% contra 48,2% [V]. (Una versión anterior de este documento decía 12; era un error de lectura.) Es un patrón de los datos, no un error de cálculo (contrastado con una implementación independiente). **No se interpreta:** no se conoce la participación por ámbito ni qué escuelas componen cada estrato [P].

**Fase 4: estandarización por sector (2 estratos, pesos nacionales: estatal 0,7307 y privado 0,2693).**

- **Verificación:** con los pesos propios de cada jurisdicción se recupera el valor observado (prueba interna en el script), y los valores estandarizados y las posiciones coinciden con un cálculo independiente en Python [V].
- **Correlación de Spearman entre el ranking observado y el estandarizado:** 0,951. En la sensibilidad: pesos iguales, 0,939; composición de Buenos Aires, 0,953; 3 estratos en las 21 elegibles, 0,961; sin CABA, 0,945. El mayor cambio de posiciones por especificación va de 4 a 7 [V].
- **Mayor movimiento:** Buenos Aires pasa del puesto 5 al 12 (56,28% a 54,61%), con 33,7% de sus alumnos en escuelas privadas [V].
- **Casos puntuales:** CABA queda primera (74,55% a 70,22%); Córdoba queda segunda (64,30% a 64,23%); Formosa queda cuarta (57,34% a 59,82%), con 9,5% de sus alumnos en privadas [V].
- **Regla 5 del diseño:** 15 de las 23 diferencias entre jurisdicciones vecinas son menores a 1 punto, por lo que las posiciones del tramo medio del ranking no se interpretan [V].
- **Lectura permitida:** el ranking cambia poco al ajustar por sector, y los movimientos grandes se concentran en jurisdicciones con composición muy distinta de la nacional. La estandarización es solo por sector y no por NSE ni ámbito, así que no responde por qué difieren las jurisdicciones.
