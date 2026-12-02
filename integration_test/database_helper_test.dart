// Prueba de integración: usa SQLite real, por lo que debe ejecutarse en un
// emulador o dispositivo Android:
//   flutter test integration_test/database_helper_test.dart -d <id-dispositivo>
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:inventario_sqlite/database/database_helper.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

Future<void> _borrarBaseDeDatos() async {
  await DatabaseHelper.instance.cerrar();
  await deleteDatabase(
    join(await getDatabasesPath(), DatabaseHelper.nombreBaseDatos),
  );
}

Producto _producto(String nombre, {double precio = 1.0, int cantidad = 1}) {
  return Producto(nombre: nombre, precio: precio, cantidad: cantidad);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final baseDatos = DatabaseHelper.instance;

  setUp(_borrarBaseDeDatos);
  // Deja la base vacía para que las pruebas funcionales empiecen desde cero.
  tearDownAll(_borrarBaseDeDatos);

  test('una base nueva está vacía', () async {
    expect(await baseDatos.obtenerProductos(), isEmpty);
  });

  test('insertar devuelve un id positivo y el producto se lee con ese id',
      () async {
    final id = await baseDatos.insertarProducto(
      const Producto(
        nombre: 'Cuaderno',
        descripcion: 'Rayado',
        precio: 3.5,
        cantidad: 25,
      ),
    );

    expect(id, greaterThan(0));
    final productos = await baseDatos.obtenerProductos();
    expect(productos, hasLength(1));
    expect(productos.single.id, id);
    expect(productos.single.nombre, 'Cuaderno');
    expect(productos.single.descripcion, 'Rayado');
    expect(productos.single.precio, 3.5);
    expect(productos.single.cantidad, 25);
  });

  test('obtenerProductos ordena por nombre sin distinguir mayúsculas',
      () async {
    for (final nombre in ['Regla', 'Lápiz', 'cuaderno', 'Borrador']) {
      await baseDatos.insertarProducto(_producto(nombre));
    }

    final nombres =
        (await baseDatos.obtenerProductos()).map((p) => p.nombre).toList();

    expect(nombres, ['Borrador', 'cuaderno', 'Lápiz', 'Regla']);
  });

  test('actualizar devuelve 1 y cambia solo ese registro', () async {
    final idCuaderno = await baseDatos.insertarProducto(
      _producto('Cuaderno', precio: 3.5, cantidad: 25),
    );
    await baseDatos.insertarProducto(_producto('Lápiz', precio: 0.5));

    final filas = await baseDatos.actualizarProducto(
      Producto(id: idCuaderno, nombre: 'Cuaderno', precio: 4.0, cantidad: 20),
    );

    expect(filas, 1);
    final productos = await baseDatos.obtenerProductos();
    final cuaderno = productos.firstWhere((p) => p.id == idCuaderno);
    final lapiz = productos.firstWhere((p) => p.nombre == 'Lápiz');
    expect([cuaderno.precio, cuaderno.cantidad], [4.0, 20]);
    expect([lapiz.precio, lapiz.cantidad], [0.5, 1]);
  });

  test('actualizar y eliminar un id inexistente devuelven 0', () async {
    final filasActualizadas = await baseDatos.actualizarProducto(
      const Producto(id: 999, nombre: 'Fantasma', precio: 1, cantidad: 1),
    );
    final filasEliminadas = await baseDatos.eliminarProducto(999);

    expect(filasActualizadas, 0);
    expect(filasEliminadas, 0);
  });

  test('eliminar devuelve 1 y respeta los demás registros', () async {
    final idRegla = await baseDatos.insertarProducto(_producto('Regla'));
    await baseDatos.insertarProducto(_producto('Lápiz'));

    final filas = await baseDatos.eliminarProducto(idRegla);

    expect(filas, 1);
    final nombres =
        (await baseDatos.obtenerProductos()).map((p) => p.nombre).toList();
    expect(nombres, ['Lápiz']);
  });

  test('la restricción CHECK rechaza precio y cantidad negativos', () async {
    await expectLater(
      baseDatos.insertarProducto(_producto('Malo', precio: -1)),
      throwsA(isA<BaseDatosException>()),
    );
    await expectLater(
      baseDatos.insertarProducto(_producto('Malo', cantidad: -1)),
      throwsA(isA<BaseDatosException>()),
    );
    expect(await baseDatos.obtenerProductos(), isEmpty);
  });

  test('un nombre con comilla y punto y coma se guarda literal', () async {
    const nombreHostil = "'); DROP TABLE productos;--";

    await baseDatos.insertarProducto(_producto(nombreHostil));
    await baseDatos.insertarProducto(_producto('Otro'));

    final nombres =
        (await baseDatos.obtenerProductos()).map((p) => p.nombre).toList();
    expect(nombres, contains(nombreHostil));
    expect(nombres, hasLength(2));
  });
}
