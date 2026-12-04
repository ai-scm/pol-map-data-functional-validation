# Capas - SECAD

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-006 |
| Capa | SECAD |
| Frecuencia de actualización | Pendiente por confirmar para cada fuente |
| Hora de carga del Data Lake | Pendiente por confirmar |
| Última actualización documento | 04/12/2026 |
| Responsable | Pendiente por confirmar |

## 2. Descripción

Permite consultar sobre el mapa las llamadas SECAD asociadas a riñas, hurto general y hurto violento u homicidio, por territorio y periodo.

Opciones documentadas: SECAD: Riñas; SECAD: Hurto general; SECAD: Hurto violento y homicidio.

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir `Anticipación a Fenómenos de Seguridad` y seleccionar `Mapa de Anticipación a Fenómenos de Seguridad`.
3. Ingresar a `Mapa` y elegir una sigla o unidad.
4. Abrir `Filtro por Fechas`, seleccionar día específico, rango o comparación y completar los intervalos requeridos.
5. Hacer clic en `Aplicar Filtro` y activar la opción de SECAD que se desea consultar.

<p align="center">
  <img src="Imgs/cap.png" width="200">
</p>

6. Revisar los puntos y seleccionar uno para consultar su detalle; desactivar la capa al finalizar.

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Filtro por Fechas > SECAD`

## 4. Parámetros y filtros de prueba

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla o unidad | Seleccionar el territorio de la prueba | Sí |
| Fecha y hora | Día, rango o dos intervalos para comparación | Sí |
| Capa | Seleccionar la opción que se desea consultar | Sí |

Para una sigla completa el servicio no envía filtro de unidad. Para una unidad subordinada incluye la unidad y sus descendientes. Registrar los intervalos exactos y el ámbito territorial al comparar resultados.

## 5. Fuente de datos

El servicio consulta Athena en `pon-prod-capas-iapol`: `capa_13`, `capa_12` y `capa_11`, respectivamente.

[Consultas Athena: secciones 1 a 3](../SQL/1.Athena.sql) · [Validación SECAD](../validacion-secad/README.md).

Los archivos SQL compartidos contienen ejemplos de solo lectura para DEGUV y un periodo concreto; se deben adaptar al territorio y corte de la prueba. Los archivos `SQL/1.Athena.sql` de esta carpeta contienen únicamente un comentario y no constituyen consultas de validación.

El filtro usa particiones de fecha y horas enteras; ignora los minutos. El mapa agrupa registros de la misma llamada por hora y coordenadas, por lo que sus puntos pueden ser menos que las filas consultadas.

El servicio descarta registros sin coordenadas válidas o fuera del rango geográfico configurado; el mapa también elimina filas idénticas. Por ello un conteo SQL no equivale automáticamente a los puntos visualizados. La evidencia de las consultas corresponde a la revisión indicada en los archivos compartidos; no se ejecutaron en esta actualización.

## 6. Validaciones funcionales

- [ ] La opción correspondiente aparece en el panel de capas y puede activarse y desactivarse.
- [ ] Los filtros de territorio y fechas modifican los resultados de acuerdo con la consulta.
- [ ] Los puntos aparecen en el área esperada y su detalle corresponde al registro.
- [ ] El resultado vacío y un error de consulta se distinguen durante la prueba.
- [ ] Las capas y puntos de un intervalo anterior se actualizan al aplicar otro filtro.

