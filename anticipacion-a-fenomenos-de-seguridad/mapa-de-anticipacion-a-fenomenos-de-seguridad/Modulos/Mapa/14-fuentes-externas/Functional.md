# Fuentes Externas

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-014 |
| Módulo | Fuentes Externas |
| Módulo padre | Anticipación a Fenómenos de Seguridad |
| Submódulo | Mapa de Anticipación a Fenómenos de Seguridad |
| Frecuencia de actualización | Pendiente por confirmar para cada fuente |
| Última actualización documento | 03/12/2026 |
| Responsable | Pendiente por confirmar |

## 2. Descripción

Módulo que permite visualizar capas de información territorial de contexto para una unidad seleccionada, como colegios, bancos, parques, transporte y establecimientos. Las capas disponibles se consultan desde un catálogo y se representan sobre el mapa para apoyar el análisis del territorio. El catálogo de referencia registra 52 entradas externas; la disponibilidad de cada capa depende de la unidad consultada.

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad` e ingresar a `Mapa`.
4. Seleccionar una sigla o unidad mediante `Buscar unidad`.
5. Abrir `Fuentes Externas` en el panel del mapa.
6. Activar la capa de contexto que se desea consultar.
7. Revisar la ubicación y, cuando esté disponible, seleccionar un elemento para consultar su detalle.
8. Utilizar los controles `Cámaras` o `Establecimientos Comerciales` cuando se requieran sus consultas específicas.
9. Desactivar las capas al terminar la consulta.

<p align="center">
  <img src="Imgs/mod.png" width="600">
</p>


- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Fuentes Externas`

## 4. Parámetros y filtros de prueba

| Parámetro o control | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla o unidad | Seleccionar el territorio de la prueba | Sí |
| Capa externa | Seleccionar una capa disponible para la unidad | Sí, para visualizarla |


La lista de capas se obtiene para la unidad seleccionada y puede ser menor que el catálogo global. Los controles de Cámaras y Establecimientos Comerciales son adicionales a los registros del catálogo.

## 5. Fuente de datos

El catálogo de capas se encuentra en `pon_prod_external_layers`, asociado a la categoría Fuentes Externas de `pon_prod_category`. Las capas registradas referencian archivos geográficos; su listado de referencia está en [Catálogo de Fuentes Externas](catalogo-2026-11-03.md), con corte del 03/11/2026.

La aplicación consulta las categorías disponibles por unidad y recupera cada capa mediante su identificador. Los controles de Cámaras y Establecimientos Comerciales usan consultas específicas. El proveedor, la fuente física y la frecuencia de actualización de cada capa o consulta están pendientes de confirmar.

El registro en el catálogo no acredita por sí solo que un archivo exista, esté actualizado o tenga cobertura para todas las unidades.

## 6. Validaciones funcionales

- [ ] El acceso `Fuentes Externas` aparece al seleccionar una unidad.
- [ ] Las capas disponibles se muestran en el panel para la unidad consultada.
- [ ] Cada capa puede activarse y desactivarse.
- [ ] Los elementos aparecen en el área geográfica esperada y con sus símbolos correspondientes.
- [ ] El detalle del elemento seleccionado muestra la información disponible.
- [ ] Los controles de Cámaras y Establecimientos Comerciales responden cuando se consultan.
- [ ] Se informa cuando la capa no tiene resultados o presenta un error de carga.


