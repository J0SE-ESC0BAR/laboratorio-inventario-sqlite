import 'package:flutter/material.dart';

import 'screens/lista_productos_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const InventarioApp());
}

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    final colores = ColorScheme.fromSeed(seedColor: Colors.teal);
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: colores,
        appBarTheme: AppBarTheme(
          backgroundColor: colores.primary,
          foregroundColor: colores.onPrimary,
        ),
      ),
      home: const ListaProductosScreen(),
    );
  }
}
