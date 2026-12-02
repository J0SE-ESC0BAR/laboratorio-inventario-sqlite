// Validadores del formulario de productos: funciones puras, utilizables como
// `validator` de un `TextFormField` y probables sin interfaz.

/// Convierte el texto a precio. Acepta coma decimal ("3,50") y rechaza
/// valores que Dart parsea pero no son números reales (NaN, Infinity, 1e999).
double? parsearPrecio(String texto) {
  final valor = double.tryParse(texto.trim().replaceAll(',', '.'));
  if (valor == null || !valor.isFinite) return null;
  return valor;
}

int? parsearCantidad(String texto) => int.tryParse(texto.trim());

String? validarNombre(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'El nombre es obligatorio.';
  }
  return null;
}

String? validarPrecio(String? valor) {
  final precio = parsearPrecio(valor ?? '');
  if (precio == null) return 'Ingrese un precio numérico.';
  if (precio < 0) return 'El precio no puede ser negativo.';
  return null;
}

String? validarCantidad(String? valor) {
  final cantidad = parsearCantidad(valor ?? '');
  if (cantidad == null) return 'Ingrese una cantidad entera válida.';
  if (cantidad < 0) return 'La cantidad no puede ser negativa.';
  return null;
}
