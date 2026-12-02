import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../utils/mensajes.dart';
import '../utils/validators.dart';

/// Formulario para registrar un producto nuevo o editar uno existente.
/// Al guardar con éxito cierra la pantalla devolviendo el mensaje de
/// confirmación que debe mostrar el listado.
class FormularioProductoScreen extends StatefulWidget {
  /// `null` para registrar un producto nuevo.
  final Producto? producto;

  /// Acceso a datos. Si es `null` se usa [DatabaseHelper.instance]; las
  /// pruebas inyectan un doble para no depender de SQLite.
  final DatabaseHelper? baseDatos;

  const FormularioProductoScreen({super.key, this.producto, this.baseDatos});

  @override
  State<FormularioProductoScreen> createState() =>
      _FormularioProductoScreenState();
}

class _FormularioProductoScreenState extends State<FormularioProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreCtrl;
  late final TextEditingController _descripcionCtrl;
  late final TextEditingController _precioCtrl;
  late final TextEditingController _cantidadCtrl;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final producto = widget.producto;
    _nombreCtrl = TextEditingController(text: producto?.nombre ?? '');
    _descripcionCtrl = TextEditingController(text: producto?.descripcion ?? '');
    _precioCtrl = TextEditingController(
      text: producto == null ? '' : producto.precio.toStringAsFixed(2),
    );
    _cantidadCtrl = TextEditingController(
      text: producto == null ? '' : '${producto.cantidad}',
    );
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _descripcionCtrl.dispose();
    _precioCtrl.dispose();
    _cantidadCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_guardando || !_formKey.currentState!.validate()) return;
    setState(() => _guardando = true);

    final base = widget.baseDatos ?? DatabaseHelper.instance;
    final datos = (widget.producto ?? const Producto(nombre: '', precio: 0, cantidad: 0))
        .copyWith(
      nombre: _nombreCtrl.text.trim(),
      descripcion: _descripcionCtrl.text.trim(),
      precio: parsearPrecio(_precioCtrl.text)!,
      cantidad: parsearCantidad(_cantidadCtrl.text)!,
    );

    try {
      if (_esEdicion) {
        final filas = await base.actualizarProducto(datos);
        if (filas == 0) {
          throw const BaseDatosException(
            'No se encontró el producto que intenta actualizar.',
          );
        }
      } else {
        await base.insertarProducto(datos);
      }
      if (!mounted) return;
      Navigator.pop(
        context,
        _esEdicion ? 'Producto actualizado' : 'Producto guardado',
      );
    } on BaseDatosException catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      mostrarSnackBar(context, e.mensaje, esError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nombreCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              validator: validarNombre,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descripcionCtrl,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.sentences,
              minLines: 2,
              maxLines: 4,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _precioCtrl,
              decoration: const InputDecoration(
                labelText: 'Precio',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              textInputAction: TextInputAction.next,
              validator: validarPrecio,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _cantidadCtrl,
              decoration: const InputDecoration(
                labelText: 'Cantidad',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.done,
              validator: validarCantidad,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _guardando ? null : _guardar,
              child: Text(_esEdicion ? 'Actualizar' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
