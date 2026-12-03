# Capas - Comportamientos contrarios a la convivencia

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-006 |
| Capa | Comportamientos contrarios a la convivencia |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización documento | 24/11/2026 |
| Responsable | null |

## 2. Descripción

Filtro que permite visualizar patrullas de policias asignadas a una zona de atención en tiempo real, 

## 3. Ruta de Acceso y activación de la capa

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Elegir una unidad o sigla

<p align="center">
  <img src="Imgs/filtro.png" width="600">
</p>

6. Dar clic sobre una patrulla despliega un pop up con la información relacionada a la patrulla
7. La información en el popup de cada patrulla debe cargar completamente.

<p align="center">
  <img src="Imgs/pat.png" width="200">
</p>

### Tipos de patrullas

| Color / Icono | Significado | Imagen |
|:---:|---|:---:|
| 🟢 Verde | Patrulla dentro de su cuadrante asignado. | <img src="Imgs/pat5.png" width="80"> |
| 🔴 Rojo | Patrulla fuera de su cuadrante asignado. | <img src="Imgs/pat4.png" width="80"> |
| 🟡 Amarillo | Patrulla sin movimiento durante más de 20 minutos. | <img src="Imgs/pat3.png" width="80"> |
| 🔵 Azul | Patrulla atendiendo un MDP. | <img src="Imgs/pat2.png" width="80"> |
| 🏍️ Moto | Patrulla en camino para atender un MDP. | <img src="Imgs/pat1.png" width="80"> |


`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Modulo Filtros`

## 4. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | SI |
| Unidades hijas | Todos | NO |
</p>

## 5. Fuente de datos

### Oracle (bd Policia)

- Sistema o base de datos: SIVICC
- Esquema: USR_MNVCC
- Tabla o vista: AUDITORIA_SESION_MOVIL
- Query Oracle: 

``` sql
SELECT TRUNC(FECHA, 'HH24') AS hora, COUNT(*) AS sesiones
  FROM USR_MNVCC.AUDITORIA_SESION_MOVIL
  WHERE FECHA >= TRUNC(SYSDATE)
  GROUP BY TRUNC(FECHA, 'HH24')
  ORDER BY 1;


SELECT TRUNC(FECHA, 'HH24')
          + FLOOR(TO_NUMBER(TO_CHAR(FECHA, 'MI')) / 30) * 30 / 1440 AS intervalo,
        COUNT(*) AS sesiones
  FROM USR_MNVCC.AUDITORIA_SESION_MOVIL
  WHERE FECHA >= TRUNC(SYSDATE)
  GROUP BY TRUNC(FECHA, 'HH24')
            + FLOOR(TO_NUMBER(TO_CHAR(FECHA, 'MI')) / 30) * 30 / 1440
  ORDER BY 1;
``` 
Nota: La consulta funciona en real time por lo que si la policia tiene problemas con las PDAs de los agenden va a variar el numero de registros ya que estos dependen de la sesión inciada en dichas PDAs

- Consulta a DB Policia: [Oracle.sql](SQL/2.Oracle.sql)


## 6. Validaciones funcionales

- [ ] El filtro puede activarse y desactivarse.
- [ ] Se visualiza la permanencia de patrullas de policia sobre el mapa.
- [ ] No se presentan errores al cargar los datos.
