-- Capas (Filtro por Fechas) · consultas a la base RDS (Aurora PostgreSQL) que ejecuta el servicio de capas
-- 10 de las 16 capas del panel consultan esta base; las otras 6 consultan Athena (ver 1.Athena.sql).
--
-- Servicio: POST https://addcapas.ia.policia.gov.co/bff/<capa>  (BFF capas_adicionales, ECS capas-adicionales-bff-cluster)
-- Origen del texto: código desplegado (tarea capasadicionalesbffCapasBackendTaskDefB034BAD0:35, igual a la rama dev de
-- pon-iapol-capas). Verificado contra las consultas que el servicio imprimió en su log /ecs/capas-adicionales-bff entre el
-- 2026-12-01 y el 2026-12-03: mismo texto, carácter a carácter, en las 10 capas.
--
-- Clúster pon-prod-db-postgres (Aurora PostgreSQL 17.9), base postgres, esquema public.
-- Credenciales: secreto rds-db-credentials/cluster-DVZUIGEEPCWQ6GRZHOYTT66KFQ/administrador/1761077868271
-- (el servicio usa el usuario administrador; estas consultas solo leen).
--
-- Cuerpo que envía el mapa: {"sigla", "id_unidad": [...], "timestamp_inicio": [...], "timestamp_final": [...]}
--   * Sigla completa (unidad tipo departamento o metropolitana): no envía id_unidad -> no hay filtro CODIGO_UNIDAD.
--   * Unidad subordinada: id_unidad = la unidad + todos sus descendientes -> CODIGO_UNIDAD IN (enteros).
--   * Comparación de fechas: dos intervalos -> la misma consulta se ejecuta dos veces en paralelo, una por intervalo.
--
-- Ejemplo usado abajo: sigla DEGUV, unidad 26240, de 2025-12-04 00:00:00 a 2025-12-05 07:00:00
-- (el mismo intervalo del ejemplo de 1.Athena.sql).
--
-- Filtro de tiempo (importante al comparar conteos):
--   * "<columna de fecha>" BETWEEN inicio AND fin es inclusivo y exacto al minuto: "hasta las 07:00" corta en 07:00:00.
--     En Athena es distinto: allí se incluye la hora completa (07:00-07:59:59).
--   * El mapa envía HH:MM:00, así que un fin "23:59" deja fuera 23:59:01-23:59:59.
--
-- Después de la consulta:
--   * El servicio descarta filas sin coordenadas o fuera de Colombia (longitud -82..-66, latitud -5..15).
--     Si no queda ninguna, responde 204.
--   * El mapa quita las filas idénticas (mismas propiedades y coordenadas). En "Solo positivos" también filtra
--     tiene_antecedentes = true en el navegador (redundante con el filtro de la consulta).

-- ─────────────────────────────────────────────────────────────────────────────
-- ANTECEDENTES (tablas auditoria_cons_*_v2)
-- Según la documentación del monitor (monitoreo-datos-ponal, validacion-gescov-antecedentes; no verificado en esta
-- revisión), el job de Glue V2_SIVICC-migration-to-RDS las carga cada noche desde Athena
-- pon-prod-raw-sivicc.raw_sivicc_usr_mnvcc_auditoria_cons_{persona,vehiculo,imei}.
-- ─────────────────────────────────────────────────────────────────────────────

-- 1. Antecedentes: Personas   ·  POST /antecedentes-personas  ·  columna de fecha: fecha
SELECT "latitud", "longitud", "ciudadano", "tipo_doc", "identificacion", "tiene_antecedentes", "fecha", "imei",
       "cc_funcionario", "funcionario"
FROM "public"."auditoria_cons_persona_v2"
WHERE "fecha" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240);

-- 2. Antecedentes: Vehículos   ·  POST /antecedentes-vehiculos  ·  columna de fecha: fecha_creacion
SELECT "latitud", "longitud", "placa", "clase", "tiene_antecedentes", "fecha_creacion", "usuario_creacion",
       "resultado_consulta"
FROM "public"."auditoria_cons_vehiculo_v2"
WHERE "fecha_creacion" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240);

-- 3. Antecedentes: IMEI   ·  POST /antecedentes-imei  ·  columna de fecha: fecha_creacion
SELECT "latitud", "longitud", "tiene_antecedentes", "fecha_creacion", "imei", "usuario_creacion", "maquina_creacion",
       "resultado_consulta"
FROM "public"."auditoria_cons_imei_v2"
WHERE "fecha_creacion" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240);

-- 4. Antecedentes: Personas (Solo positivos)   ·  POST /antecedentes-personas-positivo
SELECT "latitud", "longitud", "ciudadano", "tipo_doc", "identificacion", "tiene_antecedentes", "fecha", "imei",
       "cc_funcionario", "funcionario"
FROM "public"."auditoria_cons_persona_v2"
WHERE "fecha" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND tiene_antecedentes = true;

-- 5. Antecedentes: Vehículos (Solo positivos)   ·  POST /antecedentes-vehiculos-positivo
SELECT "latitud", "longitud", "placa", "clase", "tiene_antecedentes", "fecha_creacion", "usuario_creacion",
       "resultado_consulta"
FROM "public"."auditoria_cons_vehiculo_v2"
WHERE "fecha_creacion" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND tiene_antecedentes = true;

-- 6. Antecedentes: IMEI (Solo positivos)   ·  POST /antecedentes-imei-positivo
SELECT "latitud", "longitud", "tiene_antecedentes", "fecha_creacion", "imei", "usuario_creacion", "maquina_creacion",
       "resultado_consulta"
FROM "public"."auditoria_cons_imei_v2"
WHERE "fecha_creacion" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND tiene_antecedentes = true;

-- ─────────────────────────────────────────────────────────────────────────────
-- RNMC (tabla hechos_z1_v2, la misma de 15-policia-comunitaria/SQL/2.RDS-Postgres.sql; columna de fecha: fecha)
-- Las tres capas leen la misma tabla con filtros distintos. No son excluyentes entre sí: una riña con incautación
-- (articulo 27 numeral 1 e incautacion = '1') aparece en Riñas y en Incautaciones. Comportamientos excluye ambas.
-- ─────────────────────────────────────────────────────────────────────────────

-- 7. RNMC: Riñas   ·  POST /rnmc-rinas
SELECT "LATITUD", "LONGITUD", "comportamiento", "fecha", "incautacion", "Clase_Bien", "cantidad", "Mediacion_policial",
       "aplica_medida", "REGION", "Unidad", "DEPARTAMENTO", "MUNICIPIO", "ESTACION", "SUB_CAI", "CUADRANTE2", "grupoedad",
       "Nacionalidad", "articulo", "numeral"
FROM "public"."hechos_z1_v2"
WHERE "fecha" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND articulo = '27' AND numeral = '1';

-- 8. RNMC: Incautaciones   ·  POST /rnmc-incautaciones
SELECT "LATITUD", "LONGITUD", "comportamiento", "fecha", "tipo_bien", "Clase_Bien", "cantidad", "Mediacion_policial",
       "aplica_medida", "REGION", "Unidad", "DEPARTAMENTO", "MUNICIPIO", "ESTACION", "SUB_CAI", "CUADRANTE2", "grupoedad",
       "Nacionalidad", "articulo", "numeral"
FROM "public"."hechos_z1_v2"
WHERE "fecha" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND incautacion = '1';

-- 9. Comportamientos contrarios a la convivencia   ·  POST /comportamientos-contrarios-convivencia-materializados
SELECT "LATITUD", "LONGITUD", "comportamiento", "fecha", "Clase_Bien", "cantidad", "Mediacion_policial", "aplica_medida",
       "REGION", "Unidad", "DEPARTAMENTO", "MUNICIPIO", "ESTACION", "SUB_CAI", "CUADRANTE2", "grupoedad", "Nacionalidad",
       "articulo", "numeral"
FROM "public"."hechos_z1_v2"
WHERE "fecha" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240)
  AND NOT ( COALESCE(articulo, '') = '27' AND COALESCE(numeral, '') = '1' ) AND COALESCE(incautacion, '0') <> '1';

-- ─────────────────────────────────────────────────────────────────────────────
-- 10. Planes Gescov Programados   ·  POST /planes-programados-historico  ·  columna de fecha: fecha_inicio
--     Todas las columnas. Pese al prefijo v_, la tarea diaria gescop_migration (pon-iapol-capas/migrations/
--     gescop_migration/daily_update) inserta en este objeto desde Oracle DISEC y borra los registros con
--     fecha_inicio de más de 732 días: no hay planes de más de unos 2 años atrás (según el código del repositorio).
-- ─────────────────────────────────────────────────────────────────────────────
SELECT *
FROM "public"."v_planes_programados_historico"
WHERE "fecha_inicio" BETWEEN '2025-12-04 00:00:00' AND '2025-12-05 07:00:00'
  AND SIGLA = 'DEGUV' AND CODIGO_UNIDAD IN (26240);
