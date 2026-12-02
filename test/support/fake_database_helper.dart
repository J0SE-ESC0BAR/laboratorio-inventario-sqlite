import 'package:inventario_sqlite/database/database_helper.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:sqflite/sqflite.dart';

/// Doble en memoria de [DatabaseHelper] para probar las pantallas sin SQLite.
/// Registra las llamadas recibidas y permite forzar errores y esperas.
class FakeDatabaseHelper implements DatabaseHelper {
  FakeDatabaseHelper([Iterable<Producto> iniciales = const []])
      : productos = [...iniciales];

  final List<Producto> productos;
  final List<Producto> insertados = [];
  final List<Producto> actualizados = [];
  final List<int> eliminados = [];

  BaseDatosException? errorAlObtener;
  BaseDatosException? errorAlInsertar;
  BaseDatosException? errorAlActualizar;
  BaseDatosException? errorAlEliminar;

  /// Si se asigna, la operación espera a que este futuro termine.
  Future<void>? bloqueoAlObtener;
  Future<void>? bloqueoAlInsertar;

  int _siguienteId = 1;

  @override
  Future<List<Producto>> obtenerProductos() async {
    await bloqueoAlObtener;
    final error = errorAlObtener;
    if (error != null) throw error;
    return [...productos]..sort(
        (a, b) => a.nombre.toLowerCase().compareTo(b.nombre.toLowerCase()),
      );
  }

  @override
  Future<int> insertarProducto(Producto producto) async {
    await bloqueoAlInsertar;
    final error = errorAlInsertar;
    if (error != null) throw error;
    final id = _siguienteId++;
    insertados.add(producto);
    productos.add(producto.copyWith(id: id));
    return id;
  }

  @override
  Future<int> actualizarProducto(Producto producto) async {
    final error = errorAlActualizar;
    if (error != null) throw error;
    actualizados.add(producto);
    final indice = productos.indexWhere((p) => p.id == producto.id);
    if (indice < 0) return 0;
    productos[indice] = producto;
    return 1;
  }

  @override
  Future<int> eliminarProducto(int id) async {
    final error = errorAlEliminar;
    if (error != null) throw error;
    eliminados.add(id);
    final antes = productos.length;
    productos.removeWhere((p) => p.id == id);
    return antes - productos.length;
  }

  @override
  Future<void> cerrar() async {}

  @override
  Future<Database> get database =>
      throw UnimplementedError('Las pruebas de pantalla no usan SQLite.');
}
