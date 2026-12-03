# Filtros - Delitos Materializados

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-005 |
| Filtros | Delitos Materializados |
| Frecuencia de actualización | Diaria, según la documentación técnica |
| Hora de procesamiento automático | 04:15 a. m. de Colombia; fecha procesada: siete días antes de la ejecución |
| Última actualización documento | 03/12/2026 |
| Responsable | Santiago Bastos |

## 2. Descripción

Opción del panel de filtros que permite consultar un análisis de los delitos materializados y la actividad policial para una sigla o unidad, fecha y turno. Relaciona los hechos georreferenciados con los polígonos de predicción y presenta su distribución por nivel de riesgo, junto con información operativa, contexto histórico y análisis disponibles. Las categorías de riesgo corresponden a la probabilidad predictiva del modelo.

La asociación de un hecho con un polígono es espacial y no demuestra que el nivel de riesgo haya causado el delito. Los planes GESCOV incluidos corresponden a planes programados y su presencia no acredita que se hayan ejecutado.

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad` e ingresar a `Mapa`.
4. Seleccionar la sigla o unidad que se desea consultar.
5. Abrir `Capas de anticipación` en el panel de filtros.
6. Hacer clic en el botón de `Delitos materializados` para abrir la ventana de análisis.

<p align="center">
  <img src="Imgs/filtro.png" width="400">
</p>

7. Seleccionar la fecha y el turno disponibles para la consulta.
8. Revisar los indicadores, la distribución por riesgo, los detalles y el análisis disponible. Consultar las limitaciones y el estado de las fuentes antes de interpretar los resultados.

<p align="center">
  <img src="Imgs/mod.png" width="400">
</p>

<p align="center">
  <img src="Imgs/mod2.png" width="400">
</p>


`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Filtros > Delitos materializados`

La consulta se presenta en una ventana de análisis. La disponibilidad del resultado depende de que se haya procesado la combinación de territorio, fecha y turno.

## 4. Parámetros y filtros de prueba

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla o unidad | Seleccionar el territorio de la prueba | Sí |
| Fecha | Fecha del resultado que se desea consultar | Sí |
| Turno | Turno 1, 2 o 3 | Sí |
| Unidades hijas | Determinadas según el territorio seleccionado | Según la selección territorial |


El procesamiento automático documentado utiliza un desfase de siete días. Para una fecha más reciente debe confirmarse que el resultado esté disponible; no se debe asumir que corresponde al día anterior.

## 5. Fuente de datos

Según la [Documentación Técnica](<Documentación Técnica.md>), el análisis integra los polígonos de predicción del mapa y, según su disponibilidad, información de delitos y capturas de SIEDCO, datos territoriales y operativos de SIVICC, llamadas SECAD, contexto IRIS P1, incautaciones RNMC, consultas de antecedentes y planes programados GESCOV.

Los polígonos de predicción y los resultados procesados se almacenan en Amazon S3. Las fuentes analíticas incluyen información consultada en Athena y RDS. La documentación técnica detalla los recursos y fuentes de cada componente.

La información de IRIS P1 aporta contexto del corte y no representa necesariamente eventos del turno. Una fuente marcada como `no_disponible` indica que no pudo consultarse y no debe interpretarse como ausencia de registros; `disponible_sin_registros` indica una consulta disponible sin resultados.

## 6. Validaciones funcionales

- [ ] La opción `Delitos materializados` abre la ventana de análisis para el territorio seleccionado.
- [ ] Es posible seleccionar una fecha y un turno y consultar la información disponible.
- [ ] Los resultados corresponden a la sigla o unidad, fecha y turno solicitados.
- [ ] Los indicadores y el detalle presentan los delitos materializados y la información operativa disponible.
- [ ] La distribución de los hechos por nivel de riesgo coincide con la información del análisis.
- [ ] Las tendencias, el contexto histórico y las limitaciones se muestran cuando están disponibles.
- [ ] Las fuentes sin datos se distinguen de las fuentes no disponibles.
- [ ] Se informa cuando no hay resultados o cuando ocurre un error durante la consulta.
- [ ] Al cambiar de territorio, fecha o turno se actualizan los resultados y no se conservan datos de la consulta anterior.

