import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/database/database_helper.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/screens/lista_productos_screen.dart';

import 'support/fake_database_helper.dart';

const _cuaderno = Producto(
  id: 1,
  nombre: 'Cuaderno',
  descripcion: 'Rayado',
  precio: 3.5,
  cantidad: 25,
);
const _lapiz = Producto(
  id: 2,
  nombre: 'Lápiz',
  descripcion: 'Grafito HB',
  precio: 0.5,
  cantidad: 100,
);

Future<void> _abrir(WidgetTester tester, FakeDatabaseHelper baseDatos) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: ListaProductosScreen(baseDatos: baseDatos)),
  );
}

Future<void> _pedirEliminar(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Eliminar').first);
  await tester.pumpAndSettle();
}

Future<void> _confirmarEliminar(WidgetTester tester) async {
  await tester.tap(find.widgetWithText(FilledButton, 'Eliminar'));
  await tester.pumpAndSettle();
}

Finder _campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

void main() {
  group('ListaProductosScreen: lectura', () {
    testWidgets('sin productos muestra "No hay productos registrados"',
        (tester) async {
      await _abrir(tester, FakeDatabaseHelper());
      await tester.pumpAndSettle();

      expect(find.text('No hay productos registrados'), findsOneWidget);
    });

    testWidgets('mientras consulta muestra el indicador de carga',
        (tester) async {
      final compuerta = Completer<void>();
      final baseDatos = FakeDatabaseHelper([_cuaderno])
        ..bloqueoAlObtener = compuerta.future;

      await _abrir(tester, baseDatos);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      compuerta.complete();
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Cuaderno'), findsOneWidget);
    });

    testWidgets('muestra una tarjeta por producto', (tester) async {
      await _abrir(tester, FakeDatabaseHelper([_lapiz, _cuaderno]));
      await tester.pumpAndSettle();

      expect(find.text('Cuaderno'), findsOneWidget);
      expect(find.text('Lápiz'), findsOneWidget);
      expect(find.text('Precio: \$3.50'), findsOneWidget);
      expect(find.text('Cantidad: 100'), findsOneWidget);
      expect(find.text('No hay productos registrados'), findsNothing);
    });

    testWidgets('si la consulta falla muestra el error y Reintentar recupera',
        (tester) async {
      final baseDatos = FakeDatabaseHelper()
        ..errorAlObtener =
            const BaseDatosException('No se pudieron cargar los productos.');
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      expect(find.text('No se pudieron cargar los productos.'), findsOneWidget);
      expect(find.text('Reintentar'), findsOneWidget);

      baseDatos
        ..errorAlObtener = null
        ..productos.add(_cuaderno);
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();

      expect(find.text('Cuaderno'), findsOneWidget);
      expect(find.text('Reintentar'), findsNothing);
    });
  });

  group('ListaProductosScreen: eliminar', () {
    testWidgets('cancelar el diálogo conserva el producto', (tester) async {
      final baseDatos = FakeDatabaseHelper([_cuaderno]);
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      await _pedirEliminar(tester);
      expect(
        find.text('¿Eliminar "Cuaderno"? Esta acción no se puede deshacer.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(baseDatos.eliminados, isEmpty);
      expect(find.text('Cuaderno'), findsOneWidget);
      expect(find.text('Producto eliminado'), findsNothing);
    });

    testWidgets('confirmar elimina el producto y muestra "Producto eliminado"',
        (tester) async {
      final baseDatos = FakeDatabaseHelper([_cuaderno, _lapiz]);
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      await _pedirEliminar(tester);
      await _confirmarEliminar(tester);

      expect(baseDatos.eliminados, [1]);
      expect(find.text('Producto eliminado'), findsOneWidget);
      expect(find.text('Cuaderno'), findsNothing);
      expect(find.text('Lápiz'), findsOneWidget);
    });

    testWidgets('eliminar un id inexistente (0 filas) muestra error, no éxito',
        (tester) async {
      final baseDatos = FakeDatabaseHelper([_cuaderno]);
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();
      baseDatos.productos.clear();

      await _pedirEliminar(tester);
      await _confirmarEliminar(tester);

      expect(
        find.text('No se encontró el producto que intenta eliminar.'),
        findsOneWidget,
      );
      expect(find.text('Producto eliminado'), findsNothing);
    });

    testWidgets('si eliminar falla muestra el mensaje y conserva el producto',
        (tester) async {
      final baseDatos = FakeDatabaseHelper([_cuaderno])
        ..errorAlEliminar =
            const BaseDatosException('No se pudo eliminar el producto.');
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      await _pedirEliminar(tester);
      await _confirmarEliminar(tester);

      expect(find.text('No se pudo eliminar el producto.'), findsOneWidget);
      expect(find.text('Cuaderno'), findsOneWidget);
    });
  });

  group('ListaProductosScreen: registrar y editar', () {
    testWidgets('el botón + registra y el listado muestra el producto nuevo',
        (tester) async {
      final baseDatos = FakeDatabaseHelper();
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.add));
      await tester.pumpAndSettle();
      await tester.enterText(_campo('Nombre'), 'Regla');
      await tester.enterText(_campo('Precio'), '1.20');
      await tester.enterText(_campo('Cantidad'), '15');
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('Inventario'), findsOneWidget);
      expect(find.text('Regla'), findsOneWidget);
      expect(find.text('Producto guardado'), findsOneWidget);
      expect(find.text('Sin descripción'), findsOneWidget);
    });

    testWidgets('editar actualiza la tarjeta y muestra "Producto actualizado"',
        (tester) async {
      final baseDatos = FakeDatabaseHelper([_cuaderno]);
      await _abrir(tester, baseDatos);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Editar'));
      await tester.pumpAndSettle();
      await tester.enterText(_campo('Precio'), '4.00');
      await tester.enterText(_campo('Cantidad'), '20');
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();

      expect(baseDatos.actualizados.single.id, 1);
      expect(find.text('Precio: \$4.00'), findsOneWidget);
      expect(find.text('Cantidad: 20'), findsOneWidget);
      expect(find.text('Producto actualizado'), findsOneWidget);
    });
  });
}
