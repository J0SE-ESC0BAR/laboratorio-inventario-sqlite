import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventario_sqlite/models/producto.dart';
import 'package:inventario_sqlite/widgets/producto_card.dart';

Widget _envolver(Producto producto, {VoidCallback? onEditar, VoidCallback? onEliminar}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: SizedBox(
          width: 320,
          child: ProductoCard(
            producto: producto,
            onEditar: onEditar ?? () {},
            onEliminar: onEliminar ?? () {},
          ),
        ),
      ),
    ),
  );
}

void main() {
  const cuaderno = Producto(
    id: 1,
    nombre: 'Cuaderno',
    descripcion: 'Rayado',
    precio: 3.5,
    cantidad: 25,
  );

  testWidgets('muestra nombre, descripción, precio y cantidad', (tester) async {
    await tester.pumpWidget(_envolver(cuaderno));

    expect(find.text('Cuaderno'), findsOneWidget);
    expect(find.text('Rayado'), findsOneWidget);
    expect(find.text('Precio: \$3.50'), findsOneWidget);
    expect(find.text('Cantidad: 25'), findsOneWidget);
  });

  testWidgets('una descripción vacía o de espacios muestra "Sin descripción"',
      (tester) async {
    for (final descripcion in ['', '   ']) {
      await tester.pumpWidget(_envolver(cuaderno.copyWith(descripcion: descripcion)));

      expect(find.text('Sin descripción'), findsOneWidget,
          reason: 'descripción: "$descripcion"');
    }
  });

  testWidgets('los botones invocan sus callbacks', (tester) async {
    var editar = 0;
    var eliminar = 0;
    await tester.pumpWidget(_envolver(
      cuaderno,
      onEditar: () => editar++,
      onEliminar: () => eliminar++,
    ));

    await tester.tap(find.byTooltip('Editar'));
    await tester.tap(find.byTooltip('Eliminar'));

    expect([editar, eliminar], [1, 1]);
  });

  testWidgets('un nombre de 200 caracteres y una descripción larga no desbordan',
      (tester) async {
    final producto = cuaderno.copyWith(
      nombre: 'N' * 200,
      descripcion: 'descripción muy larga ' * 20,
    );

    await tester.pumpWidget(_envolver(producto));

    expect(tester.takeException(), isNull);
  });
}
