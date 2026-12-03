# Evidencias de ejecución

- **Estudiante:** José Alfonso Escobar Mejía
- **Fecha de realización:** 2 de diciembre de 2026
- **Entorno:** emulador Android Studio `Medium_Phone` (Android 12, API 31).

Las capturas de la aplicación son imágenes reales en ejecución, tomadas con `adb exec-out screencap`, sin edición, y muestran la hora de la barra de estado del emulador. Las excepciones son `E8_matriz_pruebas.png` (captura del navegador con la matriz en GitHub) y los archivos `.txt` (salida de comandos). Las pruebas P01–P20 están descritas en [`../matriz_pruebas.md`](../matriz_pruebas.md).

| Código | Archivo | Qué muestra | Prueba / requisito |
|---|---|---|---|
| E1 | `E1_base_datos.png` | La app recién iniciada tras borrar sus datos: lista vacía. | P01, RF1, RF5 |
| E1 | `E1_esquema_tabla.txt` | Salida real de `adb` y del esquema leído de `inventario.db`: tabla `productos` con PK autoincremental, `NOT NULL` y `CHECK (precio >= 0)` / `CHECK (cantidad >= 0)`. | RF1 |
| E2 | `E2_registro_formulario.png` | Formulario completado (Cuaderno, Rayado, 3.50, 25). | P02, RF2 |
| E2 | `E2_registro.png` | Listado con el SnackBar «Producto guardado» y el producto visible. | P02, RF8 |
| E3 | `E3_consulta.png` | Listado con cuatro productos ordenados alfabéticamente. | P03, P04, RF4 |
| E4 | `E4_actualizacion_antes.png` | Cuaderno con precio 3.50 y cantidad 25. | P05, RF6 |
| E4 | `E4_actualizacion_formulario.png` | Formulario de edición precargado, con el botón «Actualizar». | P05 |
| E4 | `E4_actualizacion_formulario_modificado.png` | Formulario con precio 4.00 y cantidad 20 antes de guardar. | P05 |
| E4 | `E4_actualizacion_despues.png` | Cuaderno con precio 4.00 y cantidad 20, y el SnackBar «Producto actualizado». | P05, RF8 |
| E5 | `E5_eliminacion.png` | Diálogo de confirmación para eliminar «Regla». | P06, RF7 |
| E5 | `E5_eliminacion_despues.png` | Listado sin Regla y el SnackBar «Producto eliminado». | P06, RF8 |
| E6 | `E6_validaciones.png` | Los mensajes de nombre, precio y cantidad inválidos a la vez. | P08–P11, RF3 |
| E7 | `E7_persistencia_antes.png` | Listado de 5 productos antes de cerrar la app. | P13–P15, RF9 |
| E7 | `E7_persistencia_recientes.png` | La app en la pantalla de aplicaciones recientes. | P13 |
| E7 | `E7_persistencia_cerrada.png` | Pantalla de inicio después de deslizar la app (proceso terminado). | P13 |
| E7 | `E7_persistencia.png` | La app reabierta con los mismos 5 productos. | P14, P15 |
| E8 | `E8_matriz_pruebas.png` | La matriz de pruebas completa (P01–P20) renderizada en GitHub, en captura de página completa. | Sección 10 |

## Capturas de pruebas individuales

| Archivo | Prueba |
|---|---|
| `P01_lista_vacia.png` | P01: consulta con base vacía. |
| `P03_consulta.png` | P03: consulta de un producto registrado. |
| `P04_varios_registros.png` | P04: varios registros en orden alfabético. |
| `P07_cancelar_dialogo.png`, `P07_cancelar_resultado.png` | P07: eliminar y cancelar. |
| `P08_nombre_vacio.png` | P08: nombre vacío. |
| `P09_precio_no_numerico.png` | P09: precio no numérico. |
| `P10_precio_negativo.png` | P10: precio negativo. |
| `P11_cantidad_decimal.png`, `P11_cantidad_negativa.png` | P11: cantidad 2.5 y cantidad -1. |
| `P12_descripcion_vacia.png` | P12: descripción vacía y texto «Sin descripción». |
| `P16_lista_vaciada.png`, `P16_reabierta_vacia.png` | P16: vaciar la lista, cerrar y reabrir. |
| `P17_doble_toque.png` | P17 (adicional): doble toque en Guardar. |
| `P18_error_lectura.png`, `P18_reintentar_recupera.png` | P18 (adicional, RF10): la base no se puede abrir, mensaje de error con «Reintentar», y recuperación al restaurar el archivo. |
| `P19_error_escritura.png`, `P19_guardar_tras_restaurar.png` | P19 (adicional, RF10): fallo al guardar con el SnackBar de error y formulario intacto, y guardado correcto al restaurar el permiso. |
| `P20_corrupta_lista_vacia.png`, `P20_logcat_corrupcion.txt` | P20 (adicional, hallazgo): con el archivo corrupto Android lo borra y la app muestra la lista vacía sin error; el `.txt` es el logcat real con la causa. |
