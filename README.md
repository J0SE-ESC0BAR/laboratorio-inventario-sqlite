# Laboratorio: App Inventario con base de datos local SQLite

- **Estudiante:** José Alfonso Escobar Mejía
- **Asignatura:** Técnicas de Calidad de Software
- **Actividad:** E5_A1 — Laboratorio App con base de datos local
- **Fecha de entrega:** 2 de diciembre de 2026

## Objetivo

Desarrollar una aplicación móvil llamada **Inventario** con Flutter y SQLite como almacenamiento local, aplicando separación de responsabilidades, validación de datos, manejo de errores, pruebas funcionales y documentación técnica, y entregarla mediante un repositorio de GitHub.

## Descripción de la aplicación

Inventario administra productos con las cuatro operaciones CRUD. Cada producto (`Producto`) tiene un identificador autoincremental, nombre, descripción, precio y cantidad. Los datos se guardan en una base SQLite local (`inventario.db`, tabla `productos`) y siguen disponibles después de cerrar por completo la aplicación y volver a abrirla.

La aplicación tiene dos pantallas:

- **Listado (`ListaProductosScreen`):** muestra los productos ordenados alfabéticamente en tarjetas (`ProductoCard`) con botones de editar y eliminar, un botón flotante (+) para registrar, un indicador de carga, el mensaje «No hay productos registrados» cuando la lista está vacía y una vista de error con botón «Reintentar».
- **Formulario (`FormularioProductoScreen`):** la misma pantalla sirve para registrar y para editar. El botón dice «Guardar» o «Actualizar» según el caso.

Antes de eliminar se muestra un diálogo de confirmación. Después de guardar, actualizar o eliminar se muestra un SnackBar. Si falla una operación de base de datos se muestra un mensaje de error comprensible.

## Tecnologías utilizadas

| Tecnología | Versión |
|---|---|
| Flutter | 3.47.0 (canal stable) |
| Dart | 3.13.0 |
| sqflite | 2.4.6 (`^2.4.6`) |
| path | 1.9.1 (`^1.9.1`) |
| integration_test | del SDK de Flutter (solo desarrollo) |
| Base de datos | SQLite |
| Plataforma | Android (probado en emulador Android 12, API 31) |

`sqflite` funciona en Android e iOS. La aplicación no está pensada para ejecutarse en Windows ni en Web.

## Requisitos para ejecutar el proyecto

- [Flutter SDK](https://docs.flutter.dev/get-started/install) en canal estable, versión 3.44.8 (Dart 3.12.2) o superior. Se desarrolló con 3.47.0 y se comprobó también con 3.44.8: `pub get`, `dart analyze`, las pruebas de `flutter test` y la compilación del APK.
- Android Studio con el SDK de Android y las herramientas de línea de comandos (`cmdline-tools`) instaladas.
- Un emulador de Android o un teléfono Android con la depuración USB activada.
- Git.

## Instrucciones de instalación

```bash
git clone https://github.com/J0SE-ESC0BAR/laboratorio-inventario-sqlite.git
cd laboratorio-inventario-sqlite
flutter pub get
```

## Instrucciones para ejecutar la aplicación

```bash
flutter devices        # comprueba que el emulador o teléfono aparece en la lista
flutter analyze        # debe terminar con "No issues found!"
flutter run -d <id-del-dispositivo>
```

Si no hay un emulador abierto, se puede crear y arrancar uno desde Android Studio (Device Manager) o con `flutter emulators --launch <id>`.

### Pruebas automáticas

```bash
flutter test                                                          # pruebas unitarias y de widgets
flutter test integration_test/database_helper_test.dart -d <id>       # pruebas de SQLite real en el emulador
```

La prueba de integración necesita un dispositivo o emulador Android porque usa SQLite real. Al terminar deja la base vacía.

> **Nota sobre `flutter test` en Windows con Flutter 3.47.0.** En la máquina de desarrollo el proceso `flutter_tester.exe` se cierra de forma intermitente con el código `0xC0000005` (violación de acceso). Entonces `flutter test` termina con errores «did not complete» o «Connection closed before test suite loaded» y ninguna aserción falla. Ocurrió en 4 de 30 corridas de un proyecto vacío con 20 pruebas triviales y en este proyecto la frecuencia cambió mucho con el momento: de 3 caídas en 8 corridas hasta 9 corridas seguidas en una racha. Con Flutter 3.44.8 no ocurrió en 37 corridas, incluidas las hechas justo después de esa racha. No identifiqué la causa dentro de Flutter. Si ocurre, se repite el comando o se usa Flutter 3.44.8; cuando el proceso no se cae, las 37 pruebas pasan.

## Estructura de carpetas

```
laboratorio-inventario-sqlite/
├── android/ , ios/                    Proyectos nativos generados por Flutter
├── lib/
│   ├── main.dart                      Configuración e inicio de la aplicación
│   ├── models/
│   │   └── producto.dart              Modelo Producto: toMap, fromMap, copyWith
│   ├── database/
│   │   └── database_helper.dart       Singleton de SQLite: creación de la BD y CRUD
│   ├── screens/
│   │   ├── lista_productos_screen.dart       Listado y administración
│   │   └── formulario_producto_screen.dart   Registro y edición
│   ├── widgets/
│   │   └── producto_card.dart         Tarjeta reutilizable de un producto
│   └── utils/
│       ├── validators.dart            Validadores de nombre, precio y cantidad
│       └── mensajes.dart              SnackBar compartido por las pantallas
├── test/                              Pruebas unitarias y de widgets (support/ tiene el doble de la base de datos)
├── integration_test/                  Pruebas de la base de datos en el emulador
├── docs/
│   ├── matriz_pruebas.md              Matriz de pruebas funcionales P01–P20
│   └── evidencias/                    Capturas reales y su índice
├── pubspec.yaml
├── pubspec.lock
└── README.md
```

La carpeta `utils/` es un añadido a la estructura obligatoria: concentra los validadores, que así se prueban sin interfaz, y el SnackBar que usan las dos pantallas.

## Operaciones CRUD implementadas

Todas están en `lib/database/database_helper.dart`, que es el único archivo con sentencias SQL. Cada operación usa `try/catch` y, si falla, lanza una `BaseDatosException` con un mensaje para el usuario.

| Operación | Método | Detalle |
|---|---|---|
| Create | `insertarProducto(Producto)` | Inserta con `toMap()` sin enviar `id` en registros nuevos y devuelve el id generado. |
| Read | `obtenerProductos()` | Consulta todos los registros, los convierte con `Producto.fromMap()` y los ordena por nombre sin distinguir mayúsculas (`nombre COLLATE NOCASE ASC`). |
| Update | `actualizarProducto(Producto)` | Usa `where: 'id = ?'` y `whereArgs`; devuelve las filas afectadas. La interfaz trata 0 filas como error. |
| Delete | `eliminarProducto(int id)` | Usa `where: 'id = ?'` y `whereArgs`; devuelve las filas afectadas. La interfaz pide confirmación antes de llamarlo. |

La base se crea en el primer arranque con `onCreate`:

```sql
CREATE TABLE productos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nombre TEXT NOT NULL,
  descripcion TEXT,
  precio REAL NOT NULL CHECK (precio >= 0),
  cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
)
```

### Validaciones

| Campo | Regla | Mensaje |
|---|---|---|
| Nombre | Obligatorio (los espacios solos no cuentan). | El nombre es obligatorio. |
| Precio | Numérico (acepta coma decimal; rechaza `NaN` e infinitos). | Ingrese un precio numérico. |
| Precio | Mayor o igual a cero. | El precio no puede ser negativo. |
| Cantidad | Entero. | Ingrese una cantidad entera válida. |
| Cantidad | Mayor o igual a cero. | La cantidad no puede ser negativa. |
| Descripción | Opcional; si está vacía el listado muestra «Sin descripción». | — |

## Pruebas y evidencias

- **Matriz de pruebas funcionales:** [`docs/matriz_pruebas.md`](docs/matriz_pruebas.md). Contiene las 16 pruebas del enunciado (P01–P16, todas ejecutadas en el emulador) y cuatro adicionales (P17–P20). P18 y P19 provocan fallos reales de lectura y de escritura de la base de datos para comprobar RF10; P20 es un hallazgo (ver «Limitaciones conocidas»).
- **Evidencias:** [`docs/evidencias/`](docs/evidencias/). El índice con el código de evidencia (E1–E8), el nombre del estudiante y la fecha está en [`docs/evidencias/README.md`](docs/evidencias/README.md).
- **Pruebas automáticas:** `flutter test` (37 pruebas: modelo, validadores, tarjeta y las dos pantallas) y la prueba de integración de la base de datos (8 pruebas en el emulador). Sus resultados están al final de la matriz.

## Limitaciones conocidas

- **Archivo de base de datos corrupto (P20).** Si `inventario.db` deja de ser un archivo SQLite válido, Android lo borra al abrirlo y la aplicación arranca con una base nueva y vacía, sin mostrar ningún error. Es el comportamiento por defecto de Android y no lo cambié: `openDatabase` de `sqflite` no recibe un manejador de corrupción. Los demás fallos de la base (no se puede abrir, no se puede escribir) sí muestran un mensaje de error (P18 y P19).
- La aplicación solo se probó en Android. No se probó en iOS, Windows ni Web.
- No hay migraciones de esquema (`onUpgrade`): la base es la versión 1.

## Conclusiones del estudiante

- Separar el acceso a datos en `DatabaseHelper` dejó las pantallas sin una sola sentencia SQL. Eso permitió probar el SQL de forma aislada en el emulador y que las pantallas se limitaran a mostrar resultados y errores.
- Dejar que SQLite también valide (`NOT NULL` y `CHECK`) sirve como segunda barrera: una prueba de integración confirma que un precio o una cantidad negativos se rechazan aunque se salte la validación del formulario. Las consultas con `whereArgs` hacen que un nombre como `'); DROP TABLE productos;--` se guarde como texto y no se ejecute.
- La prueba manual encontró un defecto que el código no dejaba ver: con `autovalidateMode` en el `Form`, al escribir el nombre ya aparecían errores en precio y cantidad. Primero lo reproduje con una prueba de widget que fallaba y luego lo corregí en cada campo. Escribir la prueba antes de arreglar fue lo que aseguró que el defecto era real y quedó resuelto.
- Probar la persistencia exige cerrar de verdad el proceso, no solo salir de la pantalla. Comprobé con `adb` que el proceso desaparecía al deslizar la app en «recientes» y que la lista era idéntica al reabrirla, incluyendo la edición y la eliminación hechas antes.
- Probar el requisito de errores (RF10) con fallos reales enseñó más que las pruebas con un doble: quitar permisos al archivo produjo el mensaje y el botón «Reintentar» esperados, pero un archivo corrupto no produjo ningún error, porque Android lo borra y crea otro vacío. Eso quedó documentado como limitación en lugar de ocultarlo.
- Lo más laborioso fue automatizar el emulador: `adb` no escribe tildes (hubo que usar la pulsación larga de la «a» en el teclado para «Lápiz») y las posiciones de los campos cambian cuando aparecen mensajes de error.
