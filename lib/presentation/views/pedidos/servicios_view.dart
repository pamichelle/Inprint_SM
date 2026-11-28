
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/servicio.dart';
import '../../viewmodels/servicios_viewmodel.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import 'crear_pedido_view.dart';

class ServiciosView extends StatefulWidget {
  final ServiciosViewModel viewModel;
  final PedidosViewModel? pedidosViewModel;
  final String? nombreCliente;
  final String? correoCliente;

  /// Cuando es `true` se muestra la administración completa de
  /// servicios (alta, edición y activar/desactivar). Cuando es `false`
  /// se muestra el catálogo para que el cliente elija y pida.
  final bool esAdmin;

  const ServiciosView({
    super.key,
    required this.viewModel,
    this.pedidosViewModel,
    this.nombreCliente,
    this.correoCliente,
    this.esAdmin = false,
  });

  @override
  State<ServiciosView> createState() => _ServiciosViewState();
}

class _ServiciosViewState extends State<ServiciosView> {
  String _busqueda = '';

  final Map<String, IconData> _iconos = const {
    'Lonas': Icons.panorama_outlined,
    'Tarjetas': Icons.contact_page_outlined,
    'Invitaciones': Icons.mail_outline,
    'Flyers': Icons.description_outlined,
    'Etiquetas': Icons.sell_outlined,
    'Copias e impresiones': Icons.print_outlined,
  };

  IconData _iconoPara(String nombre) =>
      _iconos[nombre] ?? Icons.category_outlined;

  void _abrirPedido(String servicio) {
    if (widget.pedidosViewModel == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CrearPedidoView(
          viewModel: widget.pedidosViewModel!,
          serviciosViewModel: widget.viewModel,
          nombreCliente: widget.nombreCliente ?? '',
          correoCliente: widget.correoCliente ?? '',
          servicioInicial: servicio,
        ),
      ),
    );
  }

  void _abrirFormulario({Servicio? servicio}) {
    final nombreController =
        TextEditingController(text: servicio?.nombre ?? '');
    final descripcionController =
        TextEditingController(text: servicio?.descripcion ?? '');
    final unidadController =
        TextEditingController(text: servicio?.unidad ?? '');

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(servicio == null ? 'Nuevo servicio' : 'Editar servicio'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nombreController,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: descripcionController,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Descripción'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: unidadController,
                  decoration: const InputDecoration(
                    labelText: 'Unidad (pieza, hoja, paquete...)',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () {
                final exito = widget.viewModel.guardarServicio(
                  existente: servicio,
                  nombre: nombreController.text,
                  descripcion: descripcionController.text,
                  unidad: unidadController.text,
                );

                if (exito) {
                  Navigator.pop(dialogContext);
                } else {
                  setState(() {});
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, _) {
        final servicios = widget.esAdmin
            ? widget.viewModel.buscar(_busqueda)
            : widget.viewModel
                .buscar(_busqueda)
                .where((s) => s.activo)
                .toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Servicios',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          floatingActionButton: widget.esAdmin
              ? FloatingActionButton(
                  onPressed: () => _abrirFormulario(),
                  backgroundColor: AppTheme.rosa,
                  child: const Icon(Icons.add, color: Colors.white),
                )
              : null,
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: TextField(
                    onChanged: (valor) =>
                        setState(() => _busqueda = valor.trim()),
                    decoration: const InputDecoration(
                      hintText: 'Buscar un servicio...',
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
                Expanded(
                  child: servicios.isEmpty
                      ? const Center(
                          child: Text('No se encontraron servicios.'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                          itemCount: servicios.length,
                          separatorBuilder: (context, index) =>
                              const SizedBox(height: 14),
                          itemBuilder: (context, index) {
                            final servicio = servicios[index];

                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: widget.esAdmin
                                    ? () =>
                                        _abrirFormulario(servicio: servicio)
                                    : () => _abrirPedido(servicio.nombre),
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: const Color(0xFFE8E1E5),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 58,
                                        height: 58,
                                        decoration: BoxDecoration(
                                          color: AppTheme.rosa
                                              .withValues(alpha: 0.13),
                                          borderRadius:
                                              BorderRadius.circular(16),
                                        ),
                                        child: Icon(
                                          _iconoPara(servicio.nombre),
                                          color: AppTheme.rosa,
                                          size: 30,
                                        ),
                                      ),
                                      const SizedBox(width: 14),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              servicio.nombre,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.texto,
                                              ),
                                            ),
                                            const SizedBox(height: 5),
                                            Text(
                                              servicio.descripcion,
                                              style: const TextStyle(
                                                fontSize: 13,
                                                color: Colors.black54,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              widget.esAdmin
                                                  ? 'Unidad: ${servicio.unidad}'
                                                  : 'Solicitar pedido',
                                              style: const TextStyle(
                                                color: AppTheme.rosa,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (widget.esAdmin)
                                        Switch(
                                          value: servicio.activo,
                                          onChanged: (valor) {
                                            widget.viewModel
                                                .cambiarEstadoActivo(
                                              servicio.id,
                                              valor,
                                            );
                                          },
                                        )
                                      else
                                        const Icon(
                                          Icons.arrow_forward_ios,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
