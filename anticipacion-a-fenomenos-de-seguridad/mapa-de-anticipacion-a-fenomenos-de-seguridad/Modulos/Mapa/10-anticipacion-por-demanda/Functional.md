# Anticipación por Demanda

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-010 |
| Modulo | Anticapación por demanda |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización documento | 24/11/2026 |
| Responsable | null |

## 2. Descripción

Modulo que permite visualizar las predicciones generadas bajo demanda desde el modulo Anticipación por demanda, estas solo seran visibles en las unidades y dias generados previamente, en el caso de no existir una anticipación por demanda el modulo lo indicará.

<p align="center">
  <img src="Imgs/ant.png" width="700">
</p>

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Seleccionar una unidad hija (Estación, subestación o CAI)
6. seleccionar un turno u hora especifica segun la anticpación por demanda
7. Abrir modulo anticipación por demanda y seleccionar la anticipación que se requiera consultar

<p align="center">
  <img src="Imgs/mod.png" width="700">
</p>

8. Validar las predicciones en los 3 turnos, puntos de apoyo, zonas de atención

<p align="center">
  <img src="Imgs/dem.png" width="700">
</p>

Nota: la predicción se genera unicamente con datos historicos de los delitos seleccionados en el formulario de anticipación por demanda.

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Modulo Anticipación por demanda`

## 4. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | SI |
</p>

## 5. Fuente de datos

### S3
En caso de no visualizarse el mapa de calor aun cuando esta seleccionada una unidad, turno y modulo habilitado se debe validar que la predicción exista en el bucket con ruta:

'Amazon S3 -> Buckets -> pon-prod-ml-iapol -> PrediccionMdP/ -> Año -> Semana -> Sigla -> Unidad -> Demanda -> TURNO'

En este bucket se debe seleccionar el año y semana de predicción que no se visualiza, posteriormente la sigla y el codigo de la unidad hija si se requiere (el codigo de la unidad se visualiza sobre el mapa) y finalmente el repositorio 'Demanda/', en este repositorio se debe validar la existencia de un archivo .geojson con la fecha especifica de la anticipación por demanda generada.

Dentro del subdirectorio 'Demanda' se encuentran repositorios de predicción y matrices de predicción, estos deben contener 6 archivos correspondientes a los 3 turnos del dia seleccionado en la anticipación por demanda.

Codigo unidad:

<p align="center">
  <img src="Imgs/cod.png" width="200">
</p>


## 6. Validaciones funcionales

- [ ] El filtro puede activarse y desactivarse.
- [ ] Se visualiza mapa de calor.
- [ ] No se presentan errores al cargar las predicciones como espacios o huecos dentro de la zona del mapa de calor.
