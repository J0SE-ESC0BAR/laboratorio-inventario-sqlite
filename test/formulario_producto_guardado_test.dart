import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/database/database_helper.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/screens/formulario_producto_screen.dart';

import 'support/fake_database_helper.dart';

/// Abre el formulario desde una pantalla anfitriona y guarda en
/// [resultado] el mensaje con el que se cierra (null si no se cierra).
class _Anfitrion {
  String? resultado;
}

Future<_Anfitrion> _abrir(
  WidgetTester tester,
  FakeDatabaseHelper baseDatos, {
  Producto? producto,
}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final anfitrion = _Anfitrion();
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () async {
                anfitrion.resultado = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FormularioProductoScreen(
                      producto: producto,
                      baseDatos: baseDatos,
                    ),
                  ),
                );
              },
              child: const Text('abrir'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('abrir'));
  await tester.pumpAndSettle();
  return anfitrion;
}

Finder _campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

Future<void> _llenar(
  WidgetTester tester, {
  String nombre = 'Cuaderno',
  String descripcion = '',
  String precio = '3.50',
  String cantidad = '25',
}) async {
  await tester.enterText(_campo('Nombre'), nombre);
  await tester.enterText(_campo('Descripción (opcional)'), descripcion);
  await tester.enterText(_campo('Precio'), precio);
  await tester.enterText(_campo('Cantidad'), cantidad);
}

void main() {
  group('alta', () {
    testWidgets(
        'recorta espacios, acepta coma decimal, inserta una vez y '
        'vuelve con "Producto guardado"', (tester) async {
      final baseDatos = FakeDatabaseHelper();
      final anfitrion = await _abrir(tester, baseDatos);

      await _llenar(
        tester,
        nombre: '  Cuaderno  ',
        descripcion: '   ',
        precio: '3,50',
        cantidad: ' 25 ',
      );
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      final guardado = baseDatos.insertados.single;
      expect(guardado.id, isNull);
      expect(guardado.nombre, 'Cuaderno');
      expect(guardado.descripcion, '');
      expect(guardado.precio, 3.5);
      expect(guardado.cantidad, 25);
      expect(anfitrion.resultado, 'Producto guardado');
    });

    testWidgets('un doble toque en Guardar inserta una sola vez',
        (tester) async {
      final compuerta = Completer<void>();
      final baseDatos = FakeDatabaseHelper()
        ..bloqueoAlInsertar = compuerta.future;
      final anfitrion = await _abrir(tester, baseDatos);
      await _llenar(tester);

      await tester.tap(find.text('Guardar'));
      await tester.pump();
      await tester.tap(find.text('Guardar'), warnIfMissed: false);
      await tester.pump();
      compuerta.complete();
      await tester.pumpAndSettle();

      expect(baseDatos.insertados, hasLength(1));
      expect(anfitrion.resultado, 'Producto guardado');
    });

    testWidgets('si insertar falla muestra el error y permite reintentar',
        (tester) async {
      final baseDatos = FakeDatabaseHelper()
        ..errorAlInsertar =
            const BaseDatosException('No se pudo guardar el producto.');
      final anfitrion = await _abrir(tester, baseDatos);
      await _llenar(tester);

      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(find.text('No se pudo guardar el producto.'), findsOneWidget);
      expect(find.text('Nuevo producto'), findsOneWidget);
      expect(anfitrion.resultado, isNull);
      final boton = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(boton.onPressed, isNotNull);

      baseDatos.errorAlInsertar = null;
      await tester.tap(find.text('Guardar'));
      await tester.pumpAndSettle();

      expect(baseDatos.insertados, hasLength(1));
      expect(anfitrion.resultado, 'Producto guardado');
    });
  });

  group('edición', () {
    const existente = Producto(
      id: 7,
      nombre: 'Cuaderno',
      descripcion: 'Rayado',
      precio: 3.5,
      cantidad: 25,
    );

    testWidgets('actualiza por id y vuelve con "Producto actualizado"',
        (tester) async {
      final baseDatos = FakeDatabaseHelper([existente]);
      final anfitrion = await _abrir(tester, baseDatos, producto: existente);

      await tester.enterText(_campo('Precio'), '4.00');
      await tester.enterText(_campo('Cantidad'), '20');
      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();

      final actualizado = baseDatos.actualizados.single;
      expect(actualizado.id, 7);
      expect(actualizado.nombre, 'Cuaderno');
      expect(actualizado.descripcion, 'Rayado');
      expect(actualizado.precio, 4.0);
      expect(actualizado.cantidad, 20);
      expect(baseDatos.insertados, isEmpty);
      expect(anfitrion.resultado, 'Producto actualizado');
    });

    testWidgets('actualizar un id inexistente (0 filas) muestra error y no cierra',
        (tester) async {
      final baseDatos = FakeDatabaseHelper();
      final anfitrion = await _abrir(tester, baseDatos, producto: existente);

      await tester.tap(find.text('Actualizar'));
      await tester.pumpAndSettle();

      expect(
        find.text('No se encontró el producto que intenta actualizar.'),
        findsOneWidget,
      );
      expect(find.text('Editar producto'), findsOneWidget);
      expect(anfitrion.resultado, isNull);
    });
  });
}
