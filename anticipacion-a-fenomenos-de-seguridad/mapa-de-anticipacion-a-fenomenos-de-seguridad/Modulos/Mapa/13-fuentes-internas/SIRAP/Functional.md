# Fuentes Internas - SIRAP

## 1. Identificación

<p align="center">

| Campo | Valor |
|---|---|
| ID | POL-MAPA-013 |
| Módulo | Fuentes Internas |
| Capa | Capa SIRAP |
| Frecuencia de actualización | Diaria |
| Hora de carga del Data Lake | 04:00 a. m. |
| Última actualización del caso | AAAA-MM-DD |

</p>

## 2. Descripción

Esta capa pertenece al Sistema de Información para el Registro de Actuaciones Policiales y ofrece datos georreferenciados de los últimos 12 meses. 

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
3. Activar la capa `SIRAP`.
4. Aplicar los filtros requeridos.

<p align="center">
  <img src="22i.png" width="500">
</p>

## 5. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | Si |
| Unidades hijas | Todos | No |
</p>

## 6. Fuente de datos

### Base de datos de la Policía

- Sistema o base de datos: GEOPOL
- Esquema: USR_DISEC
- Tabla o vista: V_MTRS_RIESGO_UBICACION
- Consulta a DB Policia: [Oracle.sql](sql/2.Oracle.sql)
- Query Oracle: 

``` sql
SELECT COUNT(*) 
    FROM  USR_PMU.ACTIVIDADES 
    WHERE unidad = 'MEBOG';
```

<p align="center">
<img src="20i.png" width="300">


### Data Lake en Athena

- DataSource: AwsDataCatalog
- DataBase: pon-prod-raw-geopol
- Table: raw_geopol_usr_pmu_actividades
- Consulta Athena: [athena.sql](sql/1.Athena.sql)
- Query: 

``` sql
SELECT *
    FROM "pon-prod-raw-geopol"."raw_geopol_usr_pmu_actividades"
    WHERE unidad = 'MEBOG'
```

<p align="center">
<img src="21i.png" width="300">
</p>                                     

## 7. Validaciones funcionales

- [ ] La capa puede activarse y desactivarse.
- [ ] El detalle del punto muestra los campos definidos.
- [ ] El nombre y la descripción son correctos.
- [ ] Los filtros modifican la información mostrada.
- [ ] Los puntos aparecen en el área geográfica esperada.
- [ ] La leyenda y los colores corresponden a la capa.
- [ ] No se presentan errores al cargar la información.

