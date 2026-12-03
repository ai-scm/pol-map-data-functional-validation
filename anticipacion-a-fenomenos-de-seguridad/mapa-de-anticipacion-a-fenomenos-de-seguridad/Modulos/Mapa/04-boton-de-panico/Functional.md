# Botón de Pánico

## 1. Identificación

| Campo | Valor |
|---|---|
| ID | POL-MAPA-004 |
| Módulo | Botón de Pánico |
| Frecuencia de actualización | null |
| Hora de carga del Data Lake | null |
| Última actualización documento | null |
| Responsable | null  |

## 2. Descripción

Módulo que permite visualizar a nivel nacional las alertas generadas mediante el botón de pánico de APPPOL, sin necesidad de seleccionar una sigla o unidad. Cada alerta se representa sobre el mapa con un icono de sirena y permite consultar el funcionario, la dirección, la fecha y hora, el estado y el cuadrante asociado. Cuenta con un control para activar o desactivar su visualización.

## 3. Ruta de Acceso

1. Ingresar al aplicativo `IAPOL`.
2. Abrir el módulo `Anticipación a Fenómenos de Seguridad`.
3. Seleccionar el submódulo `Mapa de Anticipación a Fenómenos de Seguridad`.
4. Ingresar a `Mapa`.
5. Hacer clic en primer modulo `Botón de Pánico`.

<p align="center">
  <img src="Imgs/mod.png" width="300">
</p>

- Ruta resumida:

`Menú principal > Anticipación a Fenómenos de Seguridad > Mapa de Anticipación a Fenómenos de Seguridad > Modulo Botón de Pánico`

## 4. Activación de la capa

1. Seleccionar y habilitar capa `Botón de Pánico`
2. Se despliega botón de pánico activo a nivel nacional proviniente de aplicativo extterno APPPOL de la policia


<p align="center">
  <img src="Imgs/boton.png" width="600">
</p>

## 5. Parámetros y filtros de prueba

<p align="center">

| Parámetro | Valor utilizado | Obligatorio |
|---|---|---|
| Sigla | Todos | No |
| Unidades hijas | Todos | No |
</p>

## 6. Fuente de datos

### Oracle (bd Policia)



- Sistema o base de datos: SIVICC
- Esquema: USR_SINAC
- Tabla o vista: GPS_BOTON_PANICO
- Usuario: USR_SINAC
- Contraseña: secrets manager
- Query Oracle: 

``` sql
SELECT * FROM 
      USR_SINAC.GPS_BOTON_PANICO
``` 
Nota: La tabla funciona real time por lo que si no hay un botón de pánico activo en oracle no se visualizará un botón en el mapa

Nota: Para validar el query en base de datos de sivicc se deben usar las credenciales de usuario sinac, estas se pueden validar en secrets manager.

- Consulta a DB Policia: [Oracle.sql](SQL/2.Oracle.sql)


## 7. Validaciones funcionales

- [ ] La capa puede activarse y desactivarse.
- [ ] El detalle del icono muestra los campos definidos.
- [ ] El nombre y la descripción son correctos.
- [ ] Los puntos aparecen en el área geográfica esperada.
- [ ] La leyenda y los colores corresponden a la capa.
- [ ] No se presentan errores al cargar la información.

## 8. Validaciones de datos

- [ ] La cantidad total coincide.
- [ ] No existen identificadores duplicados.
- [ ] La cantidad mostrada en el mapa coincide con los archivos.

## 9. Criterios de aceptación

La prueba es exitosa cuando:

1. La capa carga sin errores.
2. La fuente de Policía coinciden 
3. La cantidad del mapa coincide con el resultado esperado en bds.
4. No existen diferencias sin justificación documentada.

## 10. Conclusión
La capa se actualiza en producción el 29/10/2026