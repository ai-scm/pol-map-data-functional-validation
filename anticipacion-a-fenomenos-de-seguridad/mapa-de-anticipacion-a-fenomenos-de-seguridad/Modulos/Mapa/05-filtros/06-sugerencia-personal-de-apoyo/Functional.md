# Filtros - Sugerencia Personal Punto de Apoyo

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-005 |
| Filtros | Sugerencia Personal Punto de Apoyo |
| Frecuencia de actualización | Semanal |
| Hora de carga del Data Lake | null |
| Última actualización documento | 24/11/2026 |
| Responsable | null |

## 2. Descripción

Los Puntos de Apoyo son ubicaciones estratégicas representadas mediante círculos azules en el mapa, que sugieren al usuario final (Policía) posibles lugares para posicionar recursos. Se visualizan únicamente cuando la predicción presenta una alta probabilidad y corresponden a zonas que históricamente registran mayor actividad delictiva.

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Seleccionar una unidad (Sigla, Estación, sub estación o CAI)
6. seleccionar un turno especifico
7. Activar el filtro


<p align="center">
  <img src="Imgs/filtro.png" width="600">
</p>

8. al hacer clic sobre un personal de apoyo despliega un popup con información relacionada al delito que requiere el personal de apoyo

<p align="center">
  <img src="Imgs/pop.png" width="300">
</p>


`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Modulo Filtros`

## 4. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | NO |
</p>

## 5. Fuente de datos

### S3
En caso de no visualizarse ningun punto de apoyo en zonas del mapa rojas se debe verificar que exista el punto de apoyo en el bucket con ruta:

'Amazon S3 -> Buckets -> pon-prod-ml-iapol -> PrediccionMdP/'

En este bucket se debe seleccionar el año y semana de predicción que no se visualiza, posteriormente la sigla y el codigo de la unidad hija si se requiere (el codigo de la unidad se visualiza sobre el mapa) y finalmente el repositorio 'Prediccion/', en este repositorio se debe validar la existencia de un archivo .geojson con la fecha y hora especifica que no se visualiza sobre el mapa con nombre inicial PuntosApoyo(codigo unidad - fecha - hora).

Codigo unidad:
<p align="center">
  <img src="Imgs/cod.png" width="200">
</p>

## 6. Validaciones funcionales

- [ ] El filtro puede activarse y desactivarse.
- [ ] Se visualiza puntos azules sobre zonas de alta temperatura
- [ ] No se presentan errores al cargar los datos.
- [ ] El popup debe desplegarse
