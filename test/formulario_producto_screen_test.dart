import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/screens/formulario_producto_screen.dart';

// Estas pruebas solo ejercitan la validación del formulario: en todas el
// formulario es inválido, así que nunca se llega a tocar la base de datos.

Future<void> _abrir(WidgetTester tester, {Producto? producto}) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(home: FormularioProductoScreen(producto: producto)),
  );
}

Finder _campo(String etiqueta) => find.widgetWithText(TextFormField, etiqueta);

void main() {
  testWidgets('no muestra errores en los campos que el usuario no ha tocado',
      (tester) async {
    await _abrir(tester);

    await tester.enterText(_campo('Nombre'), 'Cuaderno');
    await tester.pump();

    expect(find.text('Ingrese un precio numérico.'), findsNothing);
    expect(find.text('Ingrese una cantidad entera válida.'), findsNothing);
  });

  testWidgets('Guardar con el formulario vacío muestra los mensajes obligatorios',
      (tester) async {
    await _abrir(tester);

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('El nombre es obligatorio.'), findsOneWidget);
    expect(find.text('Ingrese un precio numérico.'), findsOneWidget);
    expect(find.text('Ingrese una cantidad entera válida.'), findsOneWidget);
  });

  testWidgets('precio negativo y cantidad decimal muestran sus mensajes',
      (tester) async {
    await _abrir(tester);

    await tester.enterText(_campo('Nombre'), 'Cuaderno');
    await tester.enterText(_campo('Precio'), '-5');
    await tester.enterText(_campo('Cantidad'), '2.5');
    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('El precio no puede ser negativo.'), findsOneWidget);
    expect(find.text('Ingrese una cantidad entera válida.'), findsOneWidget);
  });

  testWidgets('al editar muestra "Actualizar" y los datos del producto',
      (tester) async {
    await _abrir(
      tester,
      producto: const Producto(
        id: 1,
        nombre: 'Cuaderno',
        descripcion: 'Rayado',
        precio: 3.5,
        cantidad: 25,
      ),
    );

    expect(find.text('Actualizar'), findsOneWidget);
    expect(find.text('Guardar'), findsNothing);
    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Rayado'), findsOneWidget);
    expect(find.text('3.50'), findsOneWidget);
    expect(find.text('25'), findsOneWidget);
  });
}
