# Microterritorios

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-008 |
| Módulo | Microterritorios |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización modulo | 05/11/2026 |
| Responsable | Braider Urango |

## 2. Descripción

Módulo que permite delimitar y gestionar microterritorios a nivel de sigla y sus unidades hijas. Cada área se dibuja sobre el mapa y se caracteriza mediante un nombre, delitos y comportamientos, clase de factores, factores de riesgo, capacidades institucionales y un periodo de análisis, con opción de adjuntar un documento de percepción de seguridad. Permite guardar, consultar, editar y eliminar los microterritorios, visualizar sus límites y revisar los análisis disponibles para apoyar la planificación y el seguimiento de las intervenciones policiales.

## 3. Ruta de Acceso

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Hacer clic en el modulo `Microterritorios`.

<p align="center">
  <img src="Imgs/mod.png" width="300">
</p>

- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Módulo Microterritorios`

## 4. Activación de la capa

1. Seleccionar una sigla o unidad hija.
2. Abrir el módulo Microterritorioss
3. Activar la opción Dibujar Microterritorio.
4. Dibujar y cerrar el polígono sobre el mapa para delimitar el área.

<p align="center">
  <img src="Imgs/dibujo.png" width="600">
</p>

5. dar enter 
6. Ingresar el nombre y seleccionar los delitos y comportamientos, clase de factores, factores de riesgo y capacidades institucionales.
7. Definir las fechas de inicio y fin del periodo de análisis.
8. Adjuntar, opcionalmente, un documento de percepción de seguridad en formato PDF, DOC o DOCX.
Hacer clic en Guardar.

<p align="center">
  <img src="Imgs/form.png" width="200">
</p>

9. Activar Ver Microterritorios Guardados.
10. Seleccionar un microterritorio del listado para visualizar sus límites y consultar su información y los 
análisis disponibles.

<p align="center">
  <img src="Imgs/micro.png" width="600">
</p>

11. Hacer clic sobre un microterritorio para abrir su ventana de detalle.
12. Revisar en el encabezado el nombre, estado, sigla y periodo de análisis.
13. En la pestaña Análisis, consultar el diagnóstico, los tipos de casos, modalidades, lugares y horarios de ocurrencia, y la comparación con el periodo anterior.

<p align="center">
  <img src="Imgs/analisis.png" width="600">
</p>

<p align="center">
  <img src="Imgs/detalles.png" width="600">
</p>

14. Seleccionar Actividad policial para revisar la información operativa del microterritorio.

<p align="center">
  <img src="Imgs/act.png" width="600">
</p>

15. Ingresar a IRIS P1 para consultar la información relacionada disponible.

<p align="center">
  <img src="Imgs/iris.png" width="600">
</p>

16. Abrir Evaluación subjetiva para revisar la evaluación del microterritorio.

<p align="center">
  <img src="Imgs/subj.png" width="600">
</p>

17. Consultar los documentos de Percepción de seguridad y Calificación, cuando estén adjuntos.
18. Seleccionar Continuar microterritorio cuando se requiera continuar su seguimiento.
19. Cerrar la ventana mediante el botón X para regresar al mapa.



## 5. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | No |
</p>

## 6. Fuente de datos

La información siguiente se basa en la [documentación técnica de Microterritorios](<Documentación Técnica.md>), revisada el 06/11/2026. La infraestructura principal fue contrastada entonces mediante consultas de lectura; sus detalles deben verificarse para el ambiente y fecha de la prueba.

### Datos del microterritorio y documentos

El polígono, la caracterización, las fechas, los análisis y los documentos adjuntos se almacenan en Amazon S3, en el bucket `pon-prod-microterritorios`. El servicio mantiene un índice y puede guardar una copia del mismo microterritorio por cada estación que intersecta el polígono. El identificador UUID representa el microterritorio; varias copias asociadas al mismo UUID no son microterritorios diferentes.

Las geometrías de unidades base y el catálogo de delitos por sigla se consultan en S3, en el bucket `pon-prod-ml-iapol`. Las unidades base permiten identificar las estaciones que intersectan el área dibujada.

### Athena

El análisis consulta información de SIEDCO para calcular las estadísticas delictivas del territorio. Athena también se utiliza para el catálogo de factores de riesgo y para capturas por delito en `pon-prod-capas-iapol.capa_10`. El nombre exacto de la tabla utilizada para cada consulta de SIEDCO y factores de riesgo está pendiente de confirmar en la configuración vigente.

El análisis SIEDCO y las fuentes de actividad utilizan una ventana móvil de tres semanas respecto al momento de ejecución. Se descartan coordenadas inválidas y se seleccionan los puntos dentro del polígono; la documentación técnica indica que los puntos exactamente sobre el borde no se incluyen. La fecha de inicio del formulario no determina por sí sola el periodo histórico consultado.

### Oracle (bd cliente)

| Fuente | Información documentada |
|---|---|
| SIVICC — `USR_MNVCC.AUDITORIA_CONS_PERSONA` | Consultas de antecedentes de personas para el análisis de actividad policial. |
| DBOPER — `USR_CNP.CNP_HECHOS` | Información de comparendos. |
| DISEC — `USR_DISEC.VM_GENERAL_IRISP` | Contexto geográfico de IRIS P1. |

IRIS P1 se consulta como una captura geográfica de estructuras, sin la ventana temporal de tres semanas. El estado de la conexión, la fecha de consulta y los filtros efectivos deben confirmarse al ejecutar la validación.

### PostgreSQL y análisis

La documentación técnica identifica `public.hechos_z1_v2` para incautaciones RNMC, con el filtro `incautacion = '1'`, y `public.v_planes_programados_historico` para planes GESCOV programados. La programación de un plan no demuestra su ejecución.

El servicio combina el análisis delictivo, la actividad policial y el contexto IRIS P1; también puede generar resúmenes y diagnósticos narrativos. Una fuente externa o narrativa puede fallar y dejar información vacía o incompleta, por lo que un resultado vacío debe contrastarse con la disponibilidad de la fuente.

La actualización documentada se solicita diariamente para microterritorios elegibles con al menos 21 días desde la fecha de inicio. Una solicitud aceptada o una fecha de análisis actual no garantizan por sí solas que todas las fuentes se hayan procesado correctamente.


## 7. Validaciones funcionales

- [ ] La capa puede activarse y desactivarse.
- [ ] El detalle del punto muestra los campos definidos.
- [ ] El nombre y la descripción son correctos.
- [ ] Los puntos aparecen en el área geográfica esperada.
- [ ] No se presentan errores al cargar la información.
- [ ] El formulario permite guardar y recuperar la geometría, caracterización y fechas del microterritorio.
- [ ] Las pestañas de análisis, actividad policial, IRIS P1 y evaluación subjetiva muestran la información disponible.
- [ ] Los documentos adjuntos se pueden consultar cuando existen.


