import 'package:flutter/material.dart';

/// Muestra un SnackBar reemplazando el que esté visible. Los errores usan los
/// colores de error del tema, con texto de contraste suficiente.
void mostrarSnackBar(
  BuildContext context,
  String mensaje, {
  bool esError = false,
}) {
  final colores = Theme.of(context).colorScheme;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          mensaje,
          style: esError ? TextStyle(color: colores.onErrorContainer) : null,
        ),
        backgroundColor: esError ? colores.errorContainer : null,
      ),
    );
}
