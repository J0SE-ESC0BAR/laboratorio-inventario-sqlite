import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';

/// Error de una operación de base de datos, con un mensaje apto para mostrar
/// al usuario.
class BaseDatosException implements Exception {
  final String mensaje;

  const BaseDatosException(this.mensaje);

  @override
  String toString() => 'BaseDatosException: $mensaje';
}

/// Único punto de acceso a SQLite. Ninguna otra capa de la aplicación
/// contiene sentencias SQL.
class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  static const String nombreBaseDatos = 'inventario.db';
  static const String tablaProductos = 'productos';
  static const int _version = 1;

  Future<Database>? _conexion;

  /// Abre la base una sola vez; las llamadas simultáneas comparten la misma
  /// apertura. Si la apertura falla, la siguiente llamada vuelve a intentarlo.
  Future<Database> get database async {
    final conexion = _conexion ??= _abrirBaseDeDatos();
    try {
      return await conexion;
    } catch (_) {
      _conexion = null;
      rethrow;
    }
  }

  Future<Database> _abrirBaseDeDatos() async {
    final ruta = join(await getDatabasesPath(), nombreBaseDatos);
    return openDatabase(ruta, version: _version, onCreate: _crearTablas);
  }

  Future<void> _crearTablas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tablaProductos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nombre TEXT NOT NULL,
        descripcion TEXT,
        precio REAL NOT NULL CHECK (precio >= 0),
        cantidad INTEGER NOT NULL CHECK (cantidad >= 0)
      )
    ''');
  }

  /// Cierra la conexión y olvida la instancia abierta. Se usa en las pruebas
  /// para borrar y recrear la base.
  Future<void> cerrar() async {
    final conexion = _conexion;
    _conexion = null;
    if (conexion != null) {
      await (await conexion).close();
    }
  }

  /// Inserta un producto nuevo y devuelve el id que generó SQLite.
  Future<int> insertarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.insert(tablaProductos, producto.toMap());
    } on Exception {
      throw const BaseDatosException('No se pudo guardar el producto.');
    }
  }

  /// Devuelve todos los productos ordenados alfabéticamente por nombre.
  Future<List<Producto>> obtenerProductos() async {
    try {
      final db = await database;
      final filas = await db.query(
        tablaProductos,
        orderBy: 'nombre COLLATE NOCASE ASC',
      );
      return filas.map(Producto.fromMap).toList();
    } on Exception {
      throw const BaseDatosException('No se pudieron cargar los productos.');
    }
  }

  /// Actualiza el producto identificado por su id y devuelve las filas
  /// afectadas (0 si el id no existe).
  Future<int> actualizarProducto(Producto producto) async {
    try {
      final db = await database;
      return await db.update(
        tablaProductos,
        producto.toMap(),
        where: 'id = ?',
        whereArgs: [producto.id],
      );
    } on Exception {
      throw const BaseDatosException('No se pudo actualizar el producto.');
    }
  }

  /// Elimina el producto con ese id y devuelve las filas afectadas
  /// (0 si el id no existe).
  Future<int> eliminarProducto(int id) async {
    try {
      final db = await database;
      return await db.delete(
        tablaProductos,
        where: 'id = ?',
        whereArgs: [id],
      );
    } on Exception {
      throw const BaseDatosException('No se pudo eliminar el producto.');
    }
  }
}
