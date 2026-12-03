# Planes Gescov

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-009 |
| Módulo | Planes Gescov |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización modulo | 05/11/2026 |
| Responsable | Braider Urango |

## 2. Descripción

Módulo que permite visualizar sobre las siglas y/o unidades los planes preventivos programados gescov por parte de la policia, se diferencia entre planes programados y planes en ejecución, un plan en ejecución esta vinculado a la patrulla de la zona de atención especifica.

## 3. Ruta de Acceso

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Seleccionar unidad
6. Hacer clic en el modulo `Planes Gescov`.

<p align="center">
  <img src="Imgs/mod.png" width="300">
</p>

- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Seleccionar sigla > Modulo Planes Gescov`

## 4. Activación de la capa

1. Seleccionar una sigla o unidad hija.
2. Abrir el módulo Planes Gescov
3. Activar la opción planes programados y/o planes en ejecución.


<p align="center">
  <img src="Imgs/capas.png" width="600">
</p>

5. Al activar las capas se visualizan iconos correspondientes a los planes programados y en ejecución sobre el mapa
6. Dar click en uno de los iconos despliega un pop up con la información del plan gescov, la información del plan en ejecución incluye los antecedentes consultados durante la ejecución

<p align="center">
  <img src="Imgs/programados.png" width="300">
</p>

## 5. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | No |
</p>

## 6. Fuente de datos

### Athena 

La documentación técnica de esta funcionalidad identifica consultas directas a Oracle para las capas de planes programados y en ejecución. La existencia de una fuente Athena para estas dos consultas está pendiente por confirmar.

### Oracle (bd cliente)

| Capa | Fuente documentada | Información y reglas de selección |
|---|---|---|
| Planes programados | DISEC: `USR_DISEC.EVOS_PLAN` y `USR_DISEC.GESCOV_PUNTO`, con catálogos de unidades, dominios y cuadrantes | Planes y puntos vigentes, con estados 61, 62, 63 o 70. La fecha de inicio del punto debe estar entre 60 minutos antes y 60 minutos después de la hora de Oracle. |
| Planes en ejecución | SINAC: `USR_SINAC.V_PUNTOSGESCOPLANES`, relacionada con `USR_SINAC.PLANES_PREVENTIVOS` y el catálogo de cuadrantes | La selección de ejecuciones depende de las reglas de la vista Oracle. |

Las consultas SQL completas para ambas capas están en [Tecnica.md](Tecnica.md), en la sección «Consultas SQL». También están disponibles para referencia en [sql/oracle.sql](sql/oracle.sql). Para comparar los resultados se deben tener en cuenta la hora de Oracle, los filtros territoriales y la actualización de la caché descritos en esa documentación.

### Actualización y visualización

- El servicio consulta Oracle al iniciarse y después cada 20 minutos; conserva una caché en memoria para cada capa.
- Mientras una capa permanece activa, el mapa solicita los datos cada 10 minutos. Una solicitud del mapa no fuerza una nueva consulta a Oracle.
- Si falla una actualización de Oracle, se conserva la última caché disponible. Una consulta exitosa sin registros la reemplaza por una lista vacía. La respuesta no incluye la fecha de actualización de la caché.
- Los planes programados se representan con círculos azul oscuro y la letra `P`; los planes en ejecución, con círculos amarillos y la misma letra.
- El contador refleja los puntos que cumplen los filtros territoriales y están dentro del área visible del mapa; puede ser menor que el total recibido del servicio.
- El detalle de un punto en ejecución puede mostrar conteos de consultas de antecedentes de personas, vehículos e IMEI. Según el técnico, la consulta actual filtra por identificación durante las últimas dos horas; las coordenadas, el radio y las fechas recibidas no filtran esa consulta.


## 7. Validaciones funcionales

- [ ] La capa puede activarse y desactivarse.
- [ ] El detalle del punto muestra los campos definidos.
- [ ] El nombre y la descripción son correctos.
- [ ] Los filtros modifican la información mostrada.
- [ ] Los puntos aparecen en el área geográfica esperada.
- [ ] La leyenda y los colores corresponden a la capa.
- [ ] No se presentan errores al cargar la información.



### Validaciones adicionales

- [ ] Los controles de planes programados y en ejecución pueden activarse y desactivarse de forma independiente.
- [ ] Los puntos se identifican con el color correspondiente y su detalle muestra la información de la capa.
- [ ] Al mover el mapa, el contador corresponde a los puntos visibles que cumplen el filtro territorial.
- [ ] Al desactivar una capa se retiran sus puntos del mapa.
- [ ] El detalle de un plan en ejecución presenta los conteos de antecedentes disponibles y se interpreta la ventana de dos horas documentada.
- [ ] Una respuesta vacía se distingue de un error de consulta.

## 8. Validaciones de datos

- [ ] La consulta de Oracle utiliza la misma hora de referencia y las reglas de vigencia y estados documentadas para los planes programados.
- [ ] Las coordenadas, el cuadrante y la unidad de una muestra coinciden con los datos recibidos y la ubicación en el mapa.
- [ ] Los puntos mostrados se comparan con la respuesta del servicio aplicando el mismo territorio y área visible.
- [ ] Se registra el momento de la consulta y se considera la diferencia entre la actualización del backend y la del mapa.
- [ ] Los conteos de antecedentes se comparan por funcionario y ventana de tiempo equivalente.
- [ ] Las diferencias se registran con la evidencia y el corte utilizados.

Para identificar los planes programados en una comparación, la documentación técnica distingue `puntos_id` y `plan_id`. El campo `idplan` se genera con `ROWNUM` y no debe utilizarse como identificador estable.

## 9. Criterios de aceptación

La prueba es exitosa cuando:

1. Ambas capas se cargan, visualizan y desactivan correctamente.
2. Los puntos y sus detalles corresponden a la respuesta del servicio y al territorio consultado.
3. Los datos de una muestra coinciden con las fuentes Oracle después de aplicar las reglas y el corte correspondientes.
4. El contador refleja los puntos visibles y las diferencias quedan justificadas.
5. La información de antecedentes disponible se interpreta con la ventana de consulta documentada.

## 10. Conclusión

El módulo permite consultar planes programados y en ejecución a partir de las fuentes y reglas descritas en [Tecnica.md](Tecnica.md). Las validaciones añadidas están pendientes de ejecución; la documentación de las fuentes no confirma por sí sola el estado actual de los datos.
