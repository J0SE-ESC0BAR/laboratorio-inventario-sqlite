# Matriz de pruebas funcionales — App Inventario

- **Estudiante:** José Alfonso Escobar Mejía
- **Asignatura:** Técnicas de Calidad de Software
- **Fecha de ejecución:** 2 de diciembre de 2026
- **Entorno:** emulador Android Studio `Medium_Phone` (Android 12, API 31, x86_64), compilación debug, paquete `edu.curso.inventario_sqlite`.
- **Versión probada:** commit `e580139` ("Desarrollo de interfaz gráfica: listado, formulario y conexión con SQLite").
- **Estado inicial:** se borraron los datos de la app una sola vez, antes de P01 (`adb shell pm clear`). No se volvieron a borrar durante la prueba de persistencia (P13–P16).
- **Cómo se ejecutaron:** manejando el emulador con `adb` (toques, texto, capturas de pantalla y `uiautomator dump` para confirmar los textos en pantalla). Cada captura es una imagen real del emulador, sin edición. Los nombres de archivo están en la carpeta [`evidencias/`](evidencias/) y se describen en [`evidencias/README.md`](evidencias/README.md).

Datos de entrada elegidos por mí donde el enunciado no los fija: las descripciones de Lápiz («Grafito HB»), Borrador («Blanco») y Regla («30 cm»), y el producto «Goma» (0.30, 10) usado en P12.

## Resultados

| ID | Resultado obtenido | Estado | Observaciones |
|---|---|---|---|
| P01 | Con la base recién creada, la pantalla muestra el icono y el texto «No hay productos registrados». El archivo `inventario.db` existe y la tabla `productos` tiene 0 filas. | Aprobada | Evidencias: `P01_lista_vacia.png`, `E1_base_datos.png`, `E1_esquema_tabla.txt`. |
| P02 | Se registró Cuaderno / Rayado / 3.50 / 25. Al guardar volvió al listado, mostró el SnackBar «Producto guardado» y la tarjeta del producto. | Aprobada | Evidencias: `E2_registro_formulario.png` (formulario completo) y `E2_registro.png` (SnackBar y tarjeta). |
| P03 | La tarjeta muestra los cuatro datos: nombre «Cuaderno», descripción «Rayado», «Precio: $3.50» y «Cantidad: 25». | Aprobada | Evidencias: `P03_consulta.png`, `E3_consulta.png`. |
| P04 | Se registraron Lápiz (0.50, 100), Borrador (0.75, 40) y Regla (1.20, 15). El listado quedó con cuatro productos en orden Borrador, Cuaderno, Lápiz, Regla. | Aprobada | Evidencia: `P04_varios_registros.png`. «Lápiz» lleva tilde y `adb input text` no la escribe: se tecleó «L», se mantuvo pulsada la «a» del teclado Gboard y se eligió «á». Se confirmó que el campo contenía exactamente `Lápiz` antes de guardar. |
| P05 | Al editar Cuaderno el formulario vino precargado (Cuaderno, Rayado, 3.50, 25) y su botón decía «Actualizar». Se cambió a precio 4.00 y cantidad 20. El listado pasó a «Precio: $4.00 / Cantidad: 20», con SnackBar «Producto actualizado». Los demás productos no cambiaron. | Aprobada | Evidencias: `E4_actualizacion_antes.png`, `E4_actualizacion_formulario.png`, `E4_actualizacion_formulario_modificado.png`, `E4_actualizacion_despues.png`. |
| P06 | Al pulsar eliminar en Regla apareció el diálogo «¿Eliminar "Regla"?». Al confirmar, Regla desapareció del listado y se mostró el SnackBar «Producto eliminado». | Aprobada | Evidencias: `E5_eliminacion.png` (diálogo) y `E5_eliminacion_despues.png` (listado después). |
| P07 | Al pulsar eliminar en Lápiz apareció el diálogo «¿Eliminar "Lápiz"?». Al pulsar «Cancelar» el diálogo se cerró y Lápiz siguió en el listado. | Aprobada | Evidencias: `P07_cancelar_dialogo.png`, `P07_cancelar_resultado.png`. |
| P08 | Con el nombre vacío (y los demás campos válidos), al pulsar Guardar apareció «El nombre es obligatorio.» y el formulario no se cerró. | Aprobada | Evidencia: `P08_nombre_vacio.png`. |
| P09 | Con precio «abc», al pulsar Guardar apareció «Ingrese un precio numérico.» y no se guardó. | Aprobada | Evidencia: `P09_precio_no_numerico.png`. El campo muestra teclado numérico, pero `adb` puede inyectar letras igualmente; la validación las rechaza. |
| P10 | Con precio «-5», al pulsar Guardar apareció «El precio no puede ser negativo.» y no se guardó. | Aprobada | Evidencia: `P10_precio_negativo.png`. |
| P11 | Con cantidad «2.5» apareció «Ingrese una cantidad entera válida.». Con cantidad «-1» apareció «La cantidad no puede ser negativa.». En ambos casos el formulario siguió abierto. Después de P08–P11 se leyó la base y solo contenía las 3 filas válidas (Borrador, Cuaderno, Lápiz). | Aprobada | Evidencias: `P11_cantidad_decimal.png`, `P11_cantidad_negativa.png`. `E6_validaciones.png` muestra los tres mensajes (nombre, precio, cantidad) a la vez. |
| P12 | Se guardó «Goma» (0.30, 10) con la descripción vacía. El listado la muestra con el texto «Sin descripción» (en cursiva) y el SnackBar «Producto guardado». | Aprobada | Evidencia: `P12_descripcion_vacia.png`. |
| P13 | Desde la pantalla de aplicaciones recientes se deslizó la tarjeta de la app. El proceso (pid 16307) dejó de existir (`adb shell pidof` sin resultado). | Aprobada | Evidencias: `E7_persistencia_recientes.png`, `E7_persistencia_cerrada.png`. |
| P14 | Al volver a abrir la app (nuevo proceso, pid 18769) apareció el listado con los 5 productos que había antes de cerrar: Borrador, Cuaderno, Doble toque, Goma y Lápiz. | Aprobada | Evidencia: `E7_persistencia.png`. La app se reabrió con el intent de lanzador (`adb shell monkey -c android.intent.category.LAUNCHER`), que equivale a tocar su icono. |
| P15 | Los textos del listado antes y después del reinicio son idénticos: Cuaderno conserva la edición (4.00 / 20) y Regla sigue eliminada. | Aprobada | Evidencias: `E7_persistencia_antes.png` frente a `E7_persistencia.png`. La comparación se hizo también por texto con el volcado de pantalla. |
| P16 | Se eliminaron los 5 productos, se cerró la app desde recientes (pid 18769 → sin proceso) y se reabrió (pid 19167). Se muestra «No hay productos registrados» y la tabla tiene 0 filas. | Aprobada | Evidencias: `P16_lista_vaciada.png`, `P16_reabierta_vacia.png`. |

## Prueba adicional (no está en la matriz del enunciado)

| ID | Resultado obtenido | Estado | Observaciones |
|---|---|---|---|
| P17 | Se llenó un formulario válido («Doble toque», 0.10, 5) y se enviaron dos toques simultáneos sobre Guardar. La base quedó con una sola fila «Doble toque». | Aprobada | Evidencia: `P17_doble_toque.png`. No se puede afirmar si el segundo toque cayó en el botón ya deshabilitado o en el listado después de volver; en ambos casos no se duplicó el registro. |

## Defectos encontrados durante el desarrollo

- **Errores en campos sin tocar.** En una prueba manual previa a esta matriz, al escribir solo el nombre ya aparecían «Ingrese un precio numérico.» y «Ingrese una cantidad entera válida.» en los campos que aún no se habían tocado. Causa: `autovalidateMode` estaba configurado en el `Form` y no en cada campo. Se reprodujo con la prueba `test/formulario_producto_screen_test.dart` («no muestra errores en los campos que el usuario no ha tocado»), que falló, y se corrigió moviendo `autovalidateMode` a cada `TextFormField`. La matriz de arriba se ejecutó ya con esa corrección.

## Pruebas automatizadas

| Comando | Resultado |
|---|---|
| `flutter test` | 22 pruebas (modelo `Producto`, validadores, `ProductoCard` y validación del formulario): todas pasan. |
| `flutter test integration_test/database_helper_test.dart -d emulator-5554` | 8 pruebas contra SQLite real en el emulador: todas pasan. Cubren base vacía, insertar, orden alfabético, actualizar y eliminar por id, id inexistente (0 filas), restricciones `CHECK` y un nombre con comilla y punto y coma guardado literalmente. |
| `flutter analyze` | Sin errores ni avisos. |
