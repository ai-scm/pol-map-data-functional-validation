# Filtros - Zonas de Atención por Fusión

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-005 |
| Filtros | Zonas de Atención por Fusión |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización documento | 24/11/2026 |
| Responsable | null |

## 2. Descripción

Filtro que permite al cliente dividir o fusionar una zona de atención de acuerdo al personal disponible o necesidad del servicio.

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Seleccionar una unidad hija (Estación, sub estación o CAI)
6. seleccionar un turno especifico finalizado (minimo dia anterior)
7. activar o desactivar filtros zonas de atención por fusión

<p align="center">
  <img src="Imgs/filtro.png" width="300">
</p>

8. Validar cargue de lineas blancas sobre unidad seleccionada
9. Validar la distribución de zonas con el panel izquierdo

<p align="center">
  <img src="Imgs/fusion.png" width="500">
</p>


`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Modulo Filtros`

## 4. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | SI |
| Turno | Todos | SI |
</p>

## 5. Fuente de datos

### S3
En caso de no visualizarse el mapa de calor aun cuando esta seleccionada una unidad, turno y filtro habilitado se debe validar que la predicción exista en el bucket con ruta:

'Amazon S3 -> Buckets -> pon-prod-ml-iapol -> PrediccionMdP/'

En este bucket se debe seleccionar el año y semana de predicción que no se visualiza, posteriormente la sigla y el codigo de la unidad hija si se requiere (el codigo de la unidad se visualiza sobre el mapa) y finalmente el repositorio 'Optimizacion/', en este repositorio se debe validar la existencia de archivos geojson por dia, el numero de archivos que se requiere se debe validar con la misma unidad de la o las semanas anteriores.

Codigo unidad:
<p align="center">
  <img src="Imgs/cod.png" width="200">
</p>


## 6. Validaciones funcionales

- [ ] El filtro puede activarse y desactivarse.
- [ ] Las zonas presentan cambios de acuerdo al numero de zonas selecionadas en el panel izquierdo
- [ ] No se presentan errores al cargar los datos.

