-- Capas (Filtro por Fechas) · consultas de Athena que ejecuta el servicio de capas
-- 6 de las 16 capas del panel consultan Athena; las otras 10 consultan PostgreSQL (ver 2.RDS-Postgres.sql).
--
-- Servicio: POST https://addcapas.ia.policia.gov.co/bff/<capa>  (BFF capas_adicionales, ECS capas-adicionales-bff-cluster)
-- Origen del texto: código desplegado (tarea capasadicionalesbffCapasBackendTaskDefB034BAD0:35, igual a la rama dev de
-- pon-iapol-capas; main agrega SELECT DISTINCT en SECAD, pero esa versión NO está desplegada). Verificado contra las
-- consultas que producción ejecutó el 2026-12-04 (historial de Athena, workgroup primary): mismo texto, carácter a carácter.
--
-- Base de datos: "pon-prod-capas-iapol". Tablas Parquet en s3://pon-prod-raw-llamadas-unificado/homogenized/<tabla>/,
-- particionadas por sigla, codigo_unidad, anio, mes, dia (todas de tipo texto).
--
-- Cuerpo que envía el mapa: {"sigla", "id_unidad": [...], "timestamp_inicio": [...], "timestamp_final": [...]}
--   * Sigla completa (unidad tipo departamento o metropolitana): no envía id_unidad -> no hay filtro codigo_unidad.
--   * Unidad subordinada: id_unidad = la unidad + todos sus descendientes -> codigo_unidad IN ('...', '...').
--   * Comparación de fechas: dos intervalos -> la misma consulta se ejecuta dos veces en paralelo, una por intervalo.
--
-- Ejemplo usado abajo (petición real de producción): sigla DEGUV, unidad 26240, de 2025-12-04 00:00:00 a 2025-12-05 07:00:00.
--
-- Filtro de tiempo (importante al comparar conteos):
--   * Se filtra por las particiones anio/mes/dia y por una HORA entera; los minutos se ignoran.
--     "Hasta las 07:00" incluye todo 07:00-07:59:59 y "desde las 14:30" empieza a las 14:00.
--     En PostgreSQL es distinto: allí el corte es exacto al minuto (ver 2.RDS-Postgres.sql).
--   * La forma del filtro cambia si el intervalo cae en el mismo día, mes o año (plantillas al final del archivo).
--   * CAST(anio/mes/dia AS INT) impide la poda de particiones: la consulta lee más de lo necesario
--     (medido el 2026-10-27: entre 3 y 5 veces más lenta por sigla).
--
-- Después de la consulta:
--   * El servicio descarta filas sin coordenadas o fuera de Colombia (longitud -82..-66, latitud -5..15).
--     Si no queda ninguna, responde 204.
--   * El mapa dibuja en SECAD un punto por llamada (misma hora_caso y coordenadas) y prefiere el motivo que describe el
--     hecho sobre los motivos de estado (REQUIERE PATRULLA, MISION CUMPLIDA, ATENDIDO SIN RECURSO, ...). En las demás
--     capas solo quita filas idénticas. Por eso el contador del mapa puede ser menor que el conteo de la consulta.

-- ─────────────────────────────────────────────────────────────────────────────
-- 1. SECAD: Hurto violento y homicidio   ·  POST /secad-hurtos-violento-y-homicidio  ·  capa_11
--    Columna de hora: hora. El icono depende de cod_inicial_desc (homicidio / HURTO CALIFICADO).
-- ─────────────────────────────────────────────────────────────────────────────
SELECT "latitud", "longitud", "hora_caso", "prioridad", "importancia", "direccion", "cod_inicial_desc", "dpto", "sitio",
       "barrio", "motivo", "comentario"
FROM "pon-prod-capas-iapol"."capa_11"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hora AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hora AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- 2. SECAD: Hurto general   ·  POST /secad-hurtos-general  ·  capa_12
--    Columna de hora: hora.
-- ─────────────────────────────────────────────────────────────────────────────
SELECT "latitud", "longitud", "hora_caso", "hora", "prioridad", "importancia", "direccion", "cod_inicial_desc", "dpto",
       "sitio", "barrio", "motivo", "comentario"
FROM "pon-prod-capas-iapol"."capa_12"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hora AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hora AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- 3. SECAD: Riñas   ·  POST /secad-rinas  ·  capa_13
--    Columna de hora: hora.
-- ─────────────────────────────────────────────────────────────────────────────
SELECT "latitud", "longitud", "hora_caso", "hora", "prioridad", "importancia", "direccion", "cod_inicial_desc", "dpto",
       "sitio", "barrio", "motivo", "comentario"
FROM "pon-prod-capas-iapol"."capa_13"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hora AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hora AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- 4. Capturas por Delito   ·  POST /capturas-por-delito  ·  capa_10
--    Todas las columnas. Columna de hora: hora_formato_24.
-- ─────────────────────────────────────────────────────────────────────────────
SELECT *
FROM "pon-prod-capas-iapol"."capa_10"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hora_formato_24 AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hora_formato_24 AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- 5. RNMC: Mediaciones in situ   ·  POST /rnmc-mediaciones-situ  ·  capa_16_1
--    Todas las columnas. La hora se calcula de la columna fecha: hour(CAST(fecha AS timestamp)).
-- ─────────────────────────────────────────────────────────────────────────────
SELECT *
FROM "pon-prod-capas-iapol"."capa_16_1"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hour(CAST(fecha AS timestamp)) AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hour(CAST(fecha AS timestamp)) AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- 6. RNMC: Mediaciones en sala   ·  POST /rnmc-mediaciones-sala  ·  capa_16_2
--    Todas las columnas. La hora se calcula de la columna fecha: hour(CAST(fecha AS timestamp)).
-- ─────────────────────────────────────────────────────────────────────────────
SELECT *
FROM "pon-prod-capas-iapol"."capa_16_2"
WHERE sigla = 'DEGUV' AND codigo_unidad IN ('26240')
  AND CAST(anio AS INT) = 2025 AND CAST(mes AS INT) = 12
  AND CAST(dia AS INT) >= 4 AND CAST(dia AS INT) <= 5
  AND ((CAST(dia AS INT) = 4 AND CAST(hour(CAST(fecha AS timestamp)) AS INT) >= 0)
    OR (CAST(dia AS INT) > 4 AND CAST(dia AS INT) < 5)
    OR (CAST(dia AS INT) = 5 AND CAST(hour(CAST(fecha AS timestamp)) AS INT) <= 7));

-- ─────────────────────────────────────────────────────────────────────────────
-- Plantillas del filtro de tiempo (athena_service._build_partition_filters)
-- Reemplazar H por la columna de hora de la capa: hora (SECAD), hora_formato_24 (capturas) o
-- hour(CAST(fecha AS timestamp)) (mediaciones). Y1/M1/D1/h1 = inicio, Y2/M2/D2/h2 = fin (la hora sin minutos).
-- Sin id_unidad se quita "AND codigo_unidad IN (...)".
-- ─────────────────────────────────────────────────────────────────────────────

-- a) Mismo día (Día específico). Si h1 = h2 queda solo "AND CAST(H AS INT) = h1".
--    AND CAST(anio AS INT) = Y1 AND CAST(mes AS INT) = M1 AND CAST(dia AS INT) = D1
--    AND CAST(H AS INT) >= h1 AND CAST(H AS INT) <= h2

-- b) Mismo mes, días distintos (es la forma del ejemplo de arriba).
--    AND CAST(anio AS INT) = Y1 AND CAST(mes AS INT) = M1
--    AND CAST(dia AS INT) >= D1 AND CAST(dia AS INT) <= D2
--    AND ((CAST(dia AS INT) = D1 AND CAST(H AS INT) >= h1)
--      OR (CAST(dia AS INT) > D1 AND CAST(dia AS INT) < D2)
--      OR (CAST(dia AS INT) = D2 AND CAST(H AS INT) <= h2))

-- c) Mismo año, meses distintos.
--    AND CAST(anio AS INT) = Y1
--    AND CAST(mes AS INT) >= M1 AND CAST(mes AS INT) <= M2
--    AND ((CAST(mes AS INT) = M1 AND CAST(dia AS INT) >= D1
--          AND ((CAST(dia AS INT) = D1 AND CAST(H AS INT) >= h1) OR CAST(dia AS INT) > D1))
--      OR (CAST(mes AS INT) > M1 AND CAST(mes AS INT) < M2)
--      OR (CAST(mes AS INT) = M2 AND CAST(dia AS INT) <= D2
--          AND ((CAST(dia AS INT) = D2 AND CAST(H AS INT) <= h2) OR CAST(dia AS INT) < D2)))

-- d) Años distintos.
--    AND CAST(anio AS INT) >= Y1 AND CAST(anio AS INT) <= Y2
--    AND ((CAST(anio AS INT) = Y1 AND CAST(mes AS INT) >= M1
--          AND ((CAST(mes AS INT) = M1 AND CAST(dia AS INT) >= D1
--                AND ((CAST(dia AS INT) = D1 AND CAST(H AS INT) >= h1) OR CAST(dia AS INT) > D1))
--               OR CAST(mes AS INT) > M1))
--      OR (CAST(anio AS INT) > Y1 AND CAST(anio AS INT) < Y2)
--      OR (CAST(anio AS INT) = Y2 AND CAST(mes AS INT) <= M2
--          AND ((CAST(mes AS INT) = M2 AND CAST(dia AS INT) <= D2
--                AND ((CAST(dia AS INT) = D2 AND CAST(H AS INT) <= h2) OR CAST(dia AS INT) < D2))
--               OR CAST(mes AS INT) < M2)))
