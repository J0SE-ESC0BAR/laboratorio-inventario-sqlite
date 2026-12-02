import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/utils/validators.dart';

void main() {
  group('validarNombre', () {
    test('rechaza vacío, nulo y solo espacios', () {
      for (final valor in [null, '', '   ']) {
        expect(validarNombre(valor), 'El nombre es obligatorio.',
            reason: 'valor: "$valor"');
      }
    });

    test('acepta un nombre con contenido', () {
      expect(validarNombre('Lápiz'), isNull);
    });
  });

  group('validarPrecio', () {
    test('rechaza valores que no son numéricos', () {
      for (final valor in [null, '', 'abc', 'NaN', 'Infinity', '1e999', '1.2.3']) {
        expect(validarPrecio(valor), 'Ingrese un precio numérico.',
            reason: 'valor: "$valor"');
      }
    });

    test('rechaza precios negativos', () {
      expect(validarPrecio('-5'), 'El precio no puede ser negativo.');
    });

    test('acepta cero, decimales, coma decimal y espacios alrededor', () {
      for (final valor in ['0', '3.50', '3,50', ' 4 ']) {
        expect(validarPrecio(valor), isNull, reason: 'valor: "$valor"');
      }
    });

    test('parsearPrecio convierte la coma decimal', () {
      expect(parsearPrecio('3,50'), 3.5);
      expect(parsearPrecio(' 4 '), 4.0);
      expect(parsearPrecio('abc'), isNull);
    });
  });

  group('validarCantidad', () {
    test('rechaza valores que no son enteros', () {
      for (final valor in [null, '', '2.5', 'abc', '+', '99999999999999999999']) {
        expect(validarCantidad(valor), 'Ingrese una cantidad entera válida.',
            reason: 'valor: "$valor"');
      }
    });

    test('rechaza cantidades negativas', () {
      expect(validarCantidad('-1'), 'La cantidad no puede ser negativa.');
    });

    test('acepta cero, enteros y espacios alrededor', () {
      for (final valor in ['0', '25', ' 100 ']) {
        expect(validarCantidad(valor), isNull, reason: 'valor: "$valor"');
      }
    });

    test('parsearCantidad convierte enteros y rechaza decimales', () {
      expect(parsearCantidad(' 25 '), 25);
      expect(parsearCantidad('2.5'), isNull);
    });
  });
}
