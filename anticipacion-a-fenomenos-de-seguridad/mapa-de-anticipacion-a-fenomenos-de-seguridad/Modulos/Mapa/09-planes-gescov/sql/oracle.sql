-- Planes GESCOV: consultas Oracle documentadas en ../Tecnica.md.
-- Ejecutar cada consulta en la conexión y esquema correspondientes.
-- Ajustar el contexto territorial al comparar con el mapa. No se ejecutaron aquí.
-- La consulta de programados utiliza SYSDATE de Oracle y una ventana de ±60 minutos.
-- idplan usa ROWNUM; puntos_id y plan_id identifican el punto y el plan.

-- 1. Planes programados (DISEC)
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
  AND e.id_estado IN (61, 62, 63, 70);

-- 2. Planes en ejecución (SINAC)
SELECT v.*, t.cuadrante AS codigo_cuadrante, t.puntos_id,
       CASE WHEN c.codigo_cuadrante IS NOT NULL THEN
         TRIM(c.sigla_fisica) || ' - ' || SUBSTR(c.codigo_cuadrante, 23, 25)
       END AS zona_atencion, c.estacion AS estacion_nombre
FROM USR_SINAC.V_PUNTOSGESCOPLANES v
JOIN USR_SINAC.PLANES_PREVENTIVOS t ON t.id_plan = v.idprimaria
LEFT JOIN VM_CUADRANTES c ON c.cuadrante_id = t.id_cuadrante
                         AND c.codigo_cuadrante = t.cuadrante ;
