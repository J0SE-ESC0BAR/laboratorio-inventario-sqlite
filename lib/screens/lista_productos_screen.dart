import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../utils/mensajes.dart';
import '../widgets/producto_card.dart';
import 'formulario_producto_screen.dart';

/// Pantalla principal: lista los productos y permite registrar, editar y
/// eliminar.
class ListaProductosScreen extends StatefulWidget {
  /// Acceso a datos. Si es `null` se usa [DatabaseHelper.instance]; las
  /// pruebas inyectan un doble para no depender de SQLite.
  final DatabaseHelper? baseDatos;

  const ListaProductosScreen({super.key, this.baseDatos});

  @override
  State<ListaProductosScreen> createState() => _ListaProductosScreenState();
}

class _ListaProductosScreenState extends State<ListaProductosScreen> {
  DatabaseHelper get _baseDatos => widget.baseDatos ?? DatabaseHelper.instance;
  List<Producto> _productos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  /// Consulta la base y actualiza el listado. `mostrarCarga: false` refresca
  /// sin reemplazar la lista por el indicador de carga.
  Future<void> _cargarProductos({bool mostrarCarga = true}) async {
    if (mostrarCarga) {
      setState(() {
        _cargando = true;
        _error = null;
      });
    }
    try {
      final productos = await _baseDatos.obtenerProductos();
      if (!mounted) return;
      setState(() {
        _productos = productos;
        _error = null;
        _cargando = false;
      });
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.mensaje;
        _cargando = false;
      });
    }
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    final mensaje = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioProductoScreen(
          producto: producto,
          baseDatos: widget.baseDatos,
        ),
      ),
    );
    if (!mounted || mensaje == null) return;
    await _cargarProductos(mostrarCarga: false);
    if (!mounted) return;
    mostrarSnackBar(context, mensaje);
  }

  Future<void> _confirmarEliminar(Producto producto) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Eliminar "${producto.nombre}"? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true || !mounted) return;

    try {
      final filas = await _baseDatos.eliminarProducto(producto.id!);
      if (filas == 0) {
        throw const BaseDatosException(
          'No se encontró el producto que intenta eliminar.',
        );
      }
      await _cargarProductos(mostrarCarga: false);
      if (!mounted) return;
      mostrarSnackBar(context, 'Producto eliminado');
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      mostrarSnackBar(context, e.mensaje, esError: true);
    }
  }

  Widget _construirCuerpo() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return _EstadoVacio(
        icono: Icons.error_outline,
        titulo: _error!,
        accion: FilledButton.tonal(
          onPressed: _cargarProductos,
          child: const Text('Reintentar'),
        ),
      );
    }
    if (_productos.isEmpty) {
      return const _EstadoVacio(
        icono: Icons.inventory_2_outlined,
        titulo: 'No hay productos registrados',
        detalle: 'Toque el botón + para registrar el primero.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 8, bottom: 88),
      itemCount: _productos.length,
      itemBuilder: (context, indice) {
        final producto = _productos[indice];
        return ProductoCard(
          key: ValueKey(producto.id),
          producto: producto,
          onEditar: () => _abrirFormulario(producto),
          onEliminar: () => _confirmarEliminar(producto),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventario')),
      body: _construirCuerpo(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirFormulario(),
        tooltip: 'Registrar producto',
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Mensaje centrado con icono, usado para la lista vacía y para los errores.
class _EstadoVacio extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? detalle;
  final Widget? accion;

  const _EstadoVacio({
    required this.icono,
    required this.titulo,
    this.detalle,
    this.accion,
  });

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 64, color: tema.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              titulo,
              style: tema.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (detalle != null) ...[
              const SizedBox(height: 8),
              Text(
                detalle!,
                style: tema.textTheme.bodyMedium
                    ?.copyWith(color: tema.colorScheme.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
            ],
            if (accion != null) ...[
              const SizedBox(height: 16),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}
