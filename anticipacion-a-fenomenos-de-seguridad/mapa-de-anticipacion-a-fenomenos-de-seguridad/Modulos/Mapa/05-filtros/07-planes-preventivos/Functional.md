# Filtros - Planes Preventivos

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-005 |
| Filtros | Planes Preventivos |
| Frecuencia de actualización | Semanal |
| Hora de carga del Data Lake | null |
| Última actualización documento | 24/11/2026 |
| Responsable | null |

## 2. Descripción

Filtro que permite 

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Seleccionar una unidad (Sigla, Estación, sub estación o CAI)
6. seleccionar un turno especifico.
7. activar o desactivar filtro

<p align="center">
  <img src="Imgs/filtro.png" width="500">
</p>

8. Al dar clic sobre uno de los planes preventivos sugeridos despliega popup con información se los delitos relacionados al plan sugerido, los planes gescov posibles a implementar, los lugares, actividades y responsables

<p align="center">
  <img src="Imgs/pop.png" width="500">
</p>

Nota: El botón ¡Información planes preventivos! permite consultar las unidades y cuadrantes que no tienen recomendaciones por falta de datos de entrenamiento para SIEDCO o RNMC.

<p align="center">
  <img src="Imgs/mod.png" width="300">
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
Las recomendaciones se consultan desde archivos GeoJSON almacenados en Amazon S3, bajo el prefijo recomendaciones/analytics/ del bucket pon-prod-ml-iapol. Los archivos son generados por procesos de AWS Glue a partir de predicciones y modelos entrenados con información histórica de SIEDCO y RNMC. Según el documento de referencia, las recomendaciones se generan semanalmente y los modelos se reentrenan mensualmente.

## 6. Validaciones funcionales

- [ ] El filtro puede activarse y desactivarse.
- [ ] Se visualizan sugerencias de planes sobre cada cuadrante
- [ ] No se presentan errores al cargar los datos.
- [ ] Cada plan preventivo abre popup con información
- [ ] El botón ¡Información planes preventivos! permite consultar las unidades y cuadrantes que no tienen recomendaciones.
