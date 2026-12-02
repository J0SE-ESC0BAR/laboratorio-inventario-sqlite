import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';

void main() {
  group('Producto', () {
    test('toMap omite id cuando el producto es nuevo', () {
      final mapa = const Producto(
        nombre: 'Cuaderno',
        descripcion: 'Rayado',
        precio: 3.5,
        cantidad: 25,
      ).toMap();

      expect(mapa.containsKey('id'), isFalse);
      expect(mapa, {
        'nombre': 'Cuaderno',
        'descripcion': 'Rayado',
        'precio': 3.5,
        'cantidad': 25,
      });
    });

    test('toMap incluye id cuando el producto ya existe', () {
      final mapa = const Producto(
        id: 7,
        nombre: 'Regla',
        precio: 1.2,
        cantidad: 15,
      ).toMap();

      expect(mapa['id'], 7);
    });

    test('fromMap acepta precio entero y descripcion nula', () {
      final producto = Producto.fromMap({
        'id': 1,
        'nombre': 'Regla',
        'descripcion': null,
        'precio': 2,
        'cantidad': 15,
      });

      expect(producto.id, 1);
      expect(producto.precio, 2.0);
      expect(producto.descripcion, '');
    });

    test('copyWith cambia solo los campos indicados', () {
      final original = const Producto(
        id: 1,
        nombre: 'Cuaderno',
        descripcion: 'Rayado',
        precio: 3.5,
        cantidad: 25,
      );

      final modificado = original.copyWith(precio: 4.0, cantidad: 20);

      expect(modificado.id, 1);
      expect(modificado.nombre, 'Cuaderno');
      expect(modificado.descripcion, 'Rayado');
      expect(modificado.precio, 4.0);
      expect(modificado.cantidad, 20);
    });
  });
}
