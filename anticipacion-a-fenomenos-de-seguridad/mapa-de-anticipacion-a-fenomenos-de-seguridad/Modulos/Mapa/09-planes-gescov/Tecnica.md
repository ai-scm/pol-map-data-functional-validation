# Capa de planes GESCOV

## Alcance

La capa del mapa presenta puntos de planes programados y puntos de planes en ejecución. El frontend consulta el servicio `gescov_backend`, que obtiene información de bases Oracle y mantiene una caché en memoria para cada conjunto de puntos.

## Flujo de datos

1. Al activar una capa, el mapa solicita sus puntos a la API GESCOV con el encabezado `x-api-key`.
2. El backend responde con la última consulta almacenada en memoria. Las consultas a Oracle se ejecutan al iniciar el servicio y después cada 20 minutos.
3. El frontend aplica el filtro territorial configurado, filtra los puntos por el área visible y los convierte en GeoJSON con coordenadas `[longitud, latitud]`.
4. Mientras la capa permanece activa, el frontend vuelve a solicitar los datos cada 10 minutos. Al mover el mapa actualiza los puntos y el conteo visibles; al desactivar la capa elimina su representación y detiene el intervalo.

Los intervalos del frontend y del backend son independientes: una solicitud del mapa no fuerza una lectura nueva de Oracle. Si una actualización de Oracle falla, se conserva la última caché disponible; una consulta exitosa sin registros la reemplaza por una lista vacía. La caché es local a cada proceso y la respuesta no incluye fecha de actualización.

## Fuentes y reglas

| Capa | Endpoint | Fuente y selección |
| --- | --- | --- |
| Planes programados | `GET /gescov/planes-programados` | DISEC: `USR_DISEC.EVOS_PLAN` y `USR_DISEC.GESCOV_PUNTO`, con catálogos de unidades, dominios y cuadrantes. Se incluyen planes y puntos vigentes, estados `61`, `62`, `63` o `70`, y puntos cuya fecha de inicio esté entre 60 minutos antes y 60 minutos después de `SYSDATE` de Oracle. |
| Planes en ejecución | `GET /gescov/puntos-gescov` | SINAC: `USR_SINAC.V_PUNTOSGESCOPLANES`, relacionada con `USR_SINAC.PLANES_PREVENTIVOS` mediante `v.idprimaria = t.id_plan` y con el catálogo de cuadrantes. La selección de ejecuciones depende de la vista Oracle. |

Para programados, `puntos_id` identifica el punto y `plan_id` el plan; `idplan` se genera con `ROWNUM` en la consulta y no debe tratarse como identificador estable. En ambas fuentes se agregan el código de cuadrante, la zona de atención y el nombre de estación cuando se resuelven en el catálogo. Las columnas se devuelven en minúsculas; las columnas completamente nulas se omiten y los valores nulos restantes se normalizan según su tipo.

### Consultas SQL

Programados: 

```sql
SELECT ROWNUM AS idplan, d.descripcion AS plandesc, tp.descripcion AS tipoplan,
       c.sigla_fisica || ' - ' || SUBSTR(c.codigo_cuadrante, 23, 25) AS cuadrante,
       TO_CHAR(a.fecha_inicio, 'dd/mm/yyyy hh24:mi') AS fechainicio,
       TO_CHAR(a.fecha_fin, 'dd/mm/yyyy hh24:mi') AS fechafin,
       c.dependencia AS estacion, a.direccion || ' ' || a.barrio AS direccion,
       a.latitud, a.longitud, e.sigla_unidad AS fisica,
       e.id_unidad AS idunidad, u.unde_consecutivo AS undeconsecutivo,
       a.puntos_id, e.plan_id, a.cuadrante AS codigo_cuadrante,
       c.cuadrante_id AS id_cuadrante,
       CASE WHEN c.codigo_cuadrante IS NOT NULL THEN
         TRIM(c.sigla_fisica) || ' - ' || SUBSTR(c.codigo_cuadrante, 23, 25)
       END AS zona_atencion, c.estacion AS estacion_nombre
FROM USR_DISEC.EVOS_PLAN e
JOIN USR_DISEC.GESCOV_PUNTO a ON e.plan_id = a.plan_id
LEFT JOIN USR_DISEC.VM_UNIDADES u ON e.id_unidad = u.consecutivo
LEFT JOIN USR_DISEC.V_SINAC_DOMINIO d ON e.id_plan = d.id_dominio
LEFT JOIN USR_DISEC.EVOS_CTRL_DOMINIO tp ON e.id_tipo_plan = tp.dominio_id
LEFT JOIN USR_DISEC.VM_CUADRANTES c ON a.cuadrante = c.codigo_cuadrante
WHERE a.vigente = 1 AND e.vigente = 1
  AND a.fecha_inicio BETWEEN SYSDATE - (60 / 1440) AND SYSDATE + (60 / 1440)
  AND e.id_estado IN (61, 62, 63, 70)
```

En ejecución:

```sql
SELECT v.*, t.cuadrante AS codigo_cuadrante, t.puntos_id,
       CASE WHEN c.codigo_cuadrante IS NOT NULL THEN
         TRIM(c.sigla_fisica) || ' - ' || SUBSTR(c.codigo_cuadrante, 23, 25)
       END AS zona_atencion, c.estacion AS estacion_nombre
FROM USR_SINAC.V_PUNTOSGESCOPLANES v
JOIN USR_SINAC.PLANES_PREVENTIVOS t ON t.id_plan = v.idprimaria
LEFT JOIN VM_CUADRANTES c ON c.cuadrante_id = t.id_cuadrante
                         AND c.codigo_cuadrante = t.cuadrante
```

## API

La URL base configurada en el frontend es `https://addcapas.ia.policia.gov.co/gescov`. Ambos endpoints de capa son GET, no reciben parámetros y requieren `x-api-key`. Una respuesta exitosa tiene la siguiente estructura:

```json
{
  "codigo_error": false,
  "descripcion_error": "",
  "datos": []
}
```

`datos` contiene objetos con los campos obtenidos de la fuente. Entre los usados por el mapa están:

- **Programados:** `puntos_id`, `plan_id`, `plandesc`, `tipoplan`, `fechainicio`, `fechafin`, `direccion`, `latitud`, `longitud`, `cuadrante`, `codigo_cuadrante`, `zona_atencion` y `estacion_nombre`. Las fechas de la consulta de capa se formatean como `dd/mm/yyyy hh24:mi`.
- **En ejecución:** `puntos_id`, `fecha`, `funcionario`, `identificacion`, `latitud`, `longitud`, `duracion`, `minutos`, `dentrocuadrante`, `cuadrante`, `codigo_cuadrante`, `zona_atencion` y `estacion_nombre`. Los campos de la vista se incluyen mediante `v.*`.

Si la caché aún no está disponible, el endpoint responde HTTP 400 con `detail`; la ausencia del encabezado de autenticación produce HTTP 401. El middleware devuelve HTTP 500 para una clave inválida o un fallo de validación. Un error interno de los endpoints también produce HTTP 500. Una lista vacía con HTTP 200 representa una consulta exitosa sin registros, no un error de caché.

## Visualización e interacción

Los programados se representan como círculos azul oscuro con la letra `P`; los puntos en ejecución, como círculos amarillos con la misma letra. Al seleccionar un punto se abre un detalle con sus propiedades. El contador corresponde a los puntos que pasan los filtros territoriales y están dentro del área visible del mapa, no necesariamente al total recibido de la API.

Al abrir el detalle de un punto en ejecución, el frontend llama a `POST /gescov/conteo-antecedentes` con identificación, latitud, longitud, radio y fechas para mostrar los conteos de consultas de persona, vehículo e IMEI. La implementación actual consulta por identificación las últimas dos horas según `SYSDATE` en MNVCC; aunque recibe coordenadas, radio y fechas, esos valores no filtran la consulta actual.

## Componentes de referencia

- Backend: `app/routers/consultas.py`, `app/services/planes_queries.py`, `app/services/disec_service.py` y `app/services/sivicc_service.py`.
- Frontend `pon-XCrimeApp`: `src/services/api/gescovApi.js`, `src/pages/MapPage.js`, `src/pages/MapPagePopups/GescovPopup.js` y `src/pages/MapPagePopups/PlanesProgramadosHistoricoPopup.js`.
- Despliegue: `cdk/lib/gescov-query-stack.ts` enruta `/gescov/*` al servicio; las credenciales de Oracle y la clave de API se obtienen mediante AWS Secrets Manager.
 