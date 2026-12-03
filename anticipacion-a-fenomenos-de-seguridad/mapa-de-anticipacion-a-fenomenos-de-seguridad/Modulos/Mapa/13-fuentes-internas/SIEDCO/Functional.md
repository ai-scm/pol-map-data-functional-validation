# Fuentes Internas - SIEDCO

## 1. Identificación

<p align="center">

| Campo | Valor |
|---|---|
| ID | POL-MAPA-013 |
| Módulo | Fuentes Internas |
| Capa | Capa SIEDCO
| Frecuencia de actualización | Diaria |
| Hora de carga del Data Lake | 01:00 a. m. (extracción desde Oracle) y 04:30 a. m. (generación de las capas) |
| Última actualización del caso | 2026-10-13 |

</p>

## 2. Descripción

Las capas SIEDCO muestran los registros georreferenciados del Sistema de Información Estadístico, Delincuencial, Contravencional y Operativo de los últimos 6 meses: delitos (hurtos, homicidios, lesiones, violencia intrafamiliar, etc.) y actividad operativa (capturas, incautaciones y recuperaciones).


## 3. Ruta de acceso

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.

- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad`

## 4. Activación de la capa

1. Seleccionar `Sigla y/o unidad hija`
2. Abrir el modulo de `fuentes internas`.
3. Activar la capa `SIEDCO`
4. Aplicar los filtros requeridos.

## 5. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Obligatorio | Si |
| Unidades hijas | Obligatorio | No |

</p>

Los tres últimos son los filtros nuevos del servicio (sección 11.3). Aceptan varios valores separados por coma y no distinguen mayúsculas.

## 6. Fuente de datos

El dato recorre esta cadena:

| Paso | Hora | Componente | Qué hace |
|---|---|---|---|
| 1 | — | Oracle SIEDCO, `USR_ESTA.MOTIVOSPOLICIA` | Tabla de origen en la Policía. |
| 2 | 01:00 a. m. | Job de Glue `pon-prod-full-siedco-motivospolicia-temporal` | Copia la tabla completa a S3 (`raw_data_siedco_full_delitos`). |
| 3 | — | Vista de Athena `vw_delitos_corregido_schema_temporal` | Convierte tipos y agrega columnas calculadas. |
| 4 | 04:30 a. m. | Job de Glue `pon-prod-xcrime-update-fuentes-internas` | Consulta la vista por turno operativo (hora del hecho), clasifica por temática y genera los tres GeoJSON. |
| 5 | En línea | Servicio `XCrimeAppServicios`, `externalLayers/get/{id}` | Lee el GeoJSON completo, lo recorta al rectángulo que encierra el polígono de la unidad y aplica los filtros de temática. |
| 6 | En línea | Front `pon-XCrimeApp` | Recorta lo recibido con el polígono real de la unidad y aplica el filtro de fechas. |

La misma vista de Athena alimenta el tablero `02. Comparativo Delictivo (Datos crudos)`, documentado en [`informacion-estadistica-delictiva`](../../../../../../informacion-estadistica-delictiva/comparativo-delictivo-datos-crudos/README.md).

### Base de datos de la Policía

- Sistema o base de datos: SIEDCO (Oracle)
- Esquema: USR_ESTA
- Tabla o vista: MOTIVOSPOLICIA
- Conexión de Glue: `pon-prod-raw-siedco-connection`
- Consulta a DB Policia: [Oracle.sql](SQL/2.Oracle.sql)
- Query Oracle:

``` sql
SELECT tematica, COUNT(*) AS registros
FROM usr_esta.motivospolicia
GROUP BY tematica
ORDER BY registros DESC;
```

Características de la tabla (medidas el 2026-10-06):

- 2.434.659 filas y 58 columnas, todas `VARCHAR2`. Contiene solo 2025 y 2026.
- `FECHA_HECHO` es texto con formato `DD/MM/YYYY`; para filtrar por rango se convierte con `TO_DATE`.
- 29 temáticas (`TEMATICA`) y cuatro turnos (`TURNO`).
- No tiene índices: toda consulta recorre la tabla completa.
- El usuario de la conexión solo tiene permiso de lectura sobre esta tabla.

El query completo que clasifica por temática está en [Oracle.sql](SQL/2.Oracle.sql).

### Data Lake en Athena

- DataSource: AwsDataCatalog
- DataBase: pon_prod_raw_siedco_delitos_temporal
- Table: raw_data_siedco_full_delitos (copia cruda) y vw_delitos_corregido_schema_temporal (vista que usa el job)
- Ubicación en S3: `s3://pon-prod-raw-siedco-delitos-temporal/raw_data_siedco_full_delitos/`
- Consulta Athena: [athena.sql](SQL/1.Athena.sql)
- Query:

``` sql
SELECT *
FROM "pon_prod_raw_siedco_delitos_temporal"."vw_delitos_corregido_schema_temporal"
WHERE hora_24 BETWEEN 14 AND 21
AND fecha_hecho >= date '2026-04-06';
```

En la vista `fecha_hecho` ya es de tipo fecha, por lo que no necesita `TO_DATE`, y `hora_24` es numérica. Las condiciones por capa son `(hora_24 >= 22 OR hora_24 < 7)` para SIEDCO I, `hora_24 BETWEEN 7 AND 13` para SIEDCO II y `hora_24 BETWEEN 14 AND 21` para SIEDCO III. El query que ejecuta el job, con la clasificación por temática, está en [athena.sql](SQL/1.Athena.sql).

> Los archivos [athena.sql](SQL/1.Athena.sql) y [Oracle.sql](SQL/2.Oracle.sql) todavía filtran por `turno = '3 TERCERO'`; deben actualizarse a la condición por hora para reproducir las capas actuales.

### Servicio que consume el mapa

- Endpoint: `GET /XCrimeAppServicios/externalLayers/get/{id}?unidadID={unidad}`
- Catálogo de capas: tabla DynamoDB `pon_prod_external_layers` (el campo `key` es la ruta del GeoJSON en S3).
- ID de SIEDCO III: `616493ac-b3d2-4994-98d6-05423afa8414`.
- Repositorio: `pon-xcrime-appServices`, clase `ExternalLayersService`.
- Respuesta: `FeatureCollection` GeoJSON. Cada punto trae las columnas de la vista como propiedades; las que vienen nulas se omiten.

## 7. Validaciones funcionales

- [ ] La capa puede activarse y desactivarse.
- [ ] El detalle del punto muestra los campos definidos.
- [ ] El nombre y la descripción son correctos.
- [ ] Los filtros modifican la información mostrada.
- [ ] Los puntos aparecen en el área geográfica esperada.
- [ ] La leyenda y los colores corresponden a la capa.
- [ ] No se presentan errores al cargar la información.
- [ ] La capa muestra delitos (hurtos, homicidios, violencia intrafamiliar) y no solo actividad operativa.
- [ ] Cada punto trae las propiedades `categoria` y `subcategoria`.
- [ ] Los filtros `categoria`, `subcategoria` y `detalle` del servicio devuelven solo los registros esperados.
- [ ] El selector de temáticas está disponible en el mapa (front `pon-XCrimeApp`).


