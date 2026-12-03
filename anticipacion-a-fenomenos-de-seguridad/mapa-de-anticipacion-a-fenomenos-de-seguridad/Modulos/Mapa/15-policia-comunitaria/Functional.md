# Policía Comunitaria

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-015 |
| Módulo | Policía Comunitaria |
| Frecuencia de generación | Mensual, según la documentación técnica |
| Hora de carga del Data Lake | Pendiente por confirmar para cada fuente |
| Última actualización documento | 03/12/2026 |
| Responsable | Cristian Sanchez |

## 2. Descripción

Módulo que permite consultar zonas sugeridas para el trabajo de participación cívica a nivel de sigla o unidad seleccionada. Cada zona se representa como un polígono y presenta información sobre el tipo de lugar, los hechos registrados, la línea de participación cívica sugerida y su programación. Las recomendaciones se apoyan en el Manual de Gestión Comunitaria y en la información disponible de las fuentes consultadas.

## 3. Ruta de Acceso y activación de la capa

### Ruta de acceso

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa` y seleccionar una sigla o unidad mediante `Buscar unidad`.
5. Abrir el módulo `Policía Comunitaria` en el panel del mapa.

<p align="center">
  <img src="Imgs/mod.png" width="300">
</p>

- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Policía Comunitaria`

### Activación de la capa

1. Seleccionar una sigla, estación o unidad hija disponible.
2. Abrir `Policía Comunitaria` y hacer clic en `Consultar zonas`.
3. Observar los polígonos coloreados y la cantidad de zonas cargadas.
4. Activar o desactivar los tipos de zona disponibles para mostrarlos u ocultarlos.

<p align="center">
  <img src="Imgs/cap.png" width="500">
</p>

5. Hacer clic sobre una zona para abrir su tarjeta informativa.
6. Revisar el tipo de lugar, el histórico de hechos, las fuentes, la línea principal y las líneas complementarias sugeridas, cuando estén disponibles.
7. Consultar el momento crítico, la programación sugerida y la justificación de la recomendación.
8. Utilizar `Limpiar capa` para retirar las zonas del mapa.

<p align="center">
  <img src="Imgs/pop.png" width="300">
</p>


Las zonas pueden clasificarse como Espacio Público, Vida Nocturna, Educación, Transporte, Institucional, Comercial, Residencial, Residencial y Comercial, Rural, Vía Pública u Otros. El panel muestra los tipos presentes en los resultados de la consulta.

## 4. Parámetros y filtros de prueba

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla o unidad | Seleccionar el territorio de la prueba | Sí |
| Tipos de zona | Activar los tipos disponibles que se desean visualizar | Según la revisión |
| Mes procesado | Mes anterior al actual, según la fecha del equipo del usuario | Determinado por la aplicación |

Según la documentación técnica, los hechos se analizan en una ventana de tres meses que termina en el mes procesado. Las fechas sugeridas corresponden al mes siguiente al procesado. Para comparar la tarjeta con otras capas debe usarse el mismo periodo, territorio y criterios de conteo.

## 5. Fuente de datos

La [documentación técnica de Policía Comunitaria](README.md) describe la generación mensual de un GeoJSON por estación en Amazon S3. El mapa consulta los archivos correspondientes a la unidad seleccionada y representa sus zonas.

### Athena

El análisis utiliza información de SIEDCO, SIMEP, MTRS, IRIS P1, SIRAP y SECAD. Las fuentes, filtros y consultas de referencia se detallan en [SQL/1.Athena.sql](SQL/1.Athena.sql). El archivo contiene ejemplos para una estación y un periodo específicos que deben ajustarse al caso de prueba.

### RDS PostgreSQL

Los comparendos RNMC se consultan en `public.hechos_z1_v2`. Las consultas de referencia por sigla, unidad y periodo se encuentran en [SQL/2.RDS-Postgres.sql](SQL/2.RDS-Postgres.sql).

### Archivos geográficos y referencia funcional

El proceso utiliza geometrías de unidades y fuentes geográficas almacenadas en S3. También consulta los archivos diarios de análisis de homicidios y emplea el [Manual de Gestión Comunitaria](Manual_gestion_comunitaria.pdf) para relacionar las zonas con líneas de participación cívica.

El análisis puede generarse con alguna fuente interna no disponible. Una tarjeta vacía o con información parcial requiere revisar el estado de las fuentes; no acredita por sí sola que no hayan ocurrido hechos.

## 6. Validaciones funcionales

- [ ] El acceso `Policía Comunitaria` aparece después de seleccionar una unidad.
- [ ] `Consultar zonas` carga los polígonos y el contador correspondiente.
- [ ] Los tipos de zona pueden activarse y desactivarse individualmente.
- [ ] Los colores y nombres corresponden al tipo de zona mostrado.
- [ ] Al seleccionar un polígono se despliega su tarjeta informativa.
- [ ] La tarjeta muestra los datos, recomendaciones y programación disponibles para la zona.
- [ ] `Limpiar capa` retira las zonas del mapa.
- [ ] El módulo informa cuando no hay resultados o se presenta un error de consulta.
