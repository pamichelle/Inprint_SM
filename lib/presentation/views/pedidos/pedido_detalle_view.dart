import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pedido.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';
import 'cotizacion_view.dart';
import 'formulario_cotizacion_view.dart';

class PedidoDetalleView extends StatefulWidget {
  final PedidosViewModel pedidosViewModel;
  final CotizacionesViewModel cotizacionesViewModel;
  final int pedidoId;
  final bool esCliente;
  final bool puedeGestionar;

  const PedidoDetalleView({
    super.key,
    required this.pedidosViewModel,
    required this.cotizacionesViewModel,
    required this.pedidoId,
    this.esCliente = false,
    this.puedeGestionar = false,
  });

  @override
  State<PedidoDetalleView> createState() => _PedidoDetalleViewState();
}

class _PedidoDetalleViewState extends State<PedidoDetalleView> {
  Future<void> _abrirArchivo(BuildContext context, String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Este archivo no tiene un enlace de descarga '
            '(se agregó antes de activar la subida de archivos).',
          ),
        ),
      );
      return;
    }

    final uri = Uri.parse(url);
    final abierto = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!abierto && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir el archivo.')),
      );
    }
  }

  String _nombreEstado(EstadoPedido estado) {
    switch (estado) {
      case EstadoPedido.pendiente:
        return 'Pendiente';
      case EstadoPedido.enProceso:
        return 'En proceso';
      case EstadoPedido.terminado:
        return 'Terminado';
      case EstadoPedido.entregado:
        return 'Entregado';
      case EstadoPedido.cancelado:
        return 'Cancelado';
    }
  }

  void _cancelar(Pedido pedido) {
    final exito = widget.pedidosViewModel.cancelarPedido(pedido.id);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          exito
              ? 'El pedido se canceló.'
              : 'Este pedido ya no se puede cancelar.',
        ),
      ),
    );
  }

  void _abrirCotizacion(Pedido pedido) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CotizacionView(
          viewModel: widget.cotizacionesViewModel,
          pedido: pedido,
          esCliente: widget.esCliente,
        ),
      ),
    );
  }

  void _prepararCotizacion(Pedido pedido) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormularioCotizacionView(
          viewModel: widget.cotizacionesViewModel,
          pedido: pedido,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(
        [widget.pedidosViewModel, widget.cotizacionesViewModel],
      ),
      builder: (context, _) {
        final pedido = widget.pedidosViewModel.obtenerPorId(widget.pedidoId);

        if (pedido == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Pedido')),
            body: const Center(child: Text('Este pedido ya no existe.')),
          );
        }

        final cotizacion =
            widget.cotizacionesViewModel.ultimaDePedido(pedido.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(
              'Pedido #${pedido.numero}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8E1E5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Estado: ${_nombreEstado(pedido.estado)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          if (widget.puedeGestionar)
                            DropdownButton<EstadoPedido>(
                              value: pedido.estado,
                              underline: const SizedBox.shrink(),
                              items: EstadoPedido.values
                                  .map(
                                    (estado) => DropdownMenuItem(
                                      value: estado,
                                      child: Text(_nombreEstado(estado)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (nuevoEstado) {
                                if (nuevoEstado != null) {
                                  widget.pedidosViewModel.cambiarEstado(
                                    pedido.id,
                                    nuevoEstado,
                                  );
                                }
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Fecha de registro: ${pedido.fecha.day}/'
                        '${pedido.fecha.month}/${pedido.fecha.year}',
                      ),
                      if (pedido.fechaEntregaDeseada != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Entrega deseada: '
                          '${pedido.fechaEntregaDeseada!.day}/'
                          '${pedido.fechaEntregaDeseada!.month}/'
                          '${pedido.fechaEntregaDeseada!.year}',
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text('Cliente: ${pedido.nombreCliente}'),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  'Detalle del pedido',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ...pedido.detalles.map(
                  (d) => Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE8E1E5)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${d.servicio} · ${d.cantidad} piezas',
                          style:
                              const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${d.tamano} · ${d.material} · ${d.acabado}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        if (d.especificaciones.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            d.especificaciones,
                            style: const TextStyle(fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                if (pedido.comentarios.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Comentarios',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(pedido.comentarios),
                ],

                const SizedBox(height: 20),
                const Text(
                  'Archivos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                if (pedido.archivos.isEmpty)
                  const Text(
                    'No se han adjuntado archivos.',
                    style: TextStyle(color: Colors.black54),
                  )
                else
                  ...pedido.archivos.map(
                    (archivo) => ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      onTap: () => _abrirArchivo(context, archivo.url),
                      leading: const Icon(Icons.insert_drive_file_outlined),
                      title: Text(archivo.nombre),
                      subtitle: Text(
                        '${archivo.fechaCarga.day}/'
                        '${archivo.fechaCarga.month}/'
                        '${archivo.fechaCarga.year}',
                      ),
                      trailing: const Icon(
                        Icons.open_in_new,
                        size: 18,
                        color: AppTheme.morado,
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEAF3),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${pedido.total.toStringAsFixed(2)} MXN',
                        style: const TextStyle(
                          color: AppTheme.rosa,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                if (cotizacion != null)
                  OutlinedButton.icon(
                    onPressed: () => _abrirCotizacion(pedido),
                    icon: const Icon(Icons.request_quote_outlined),
                    label: const Text('Ver cotización'),
                  )
                else if (widget.puedeGestionar)
                  ElevatedButton.icon(
                    onPressed: () => _prepararCotizacion(pedido),
                    icon: const Icon(Icons.request_quote_outlined),
                    label: const Text('Preparar cotización'),
                  ),

                if (widget.esCliente && pedido.puedeCancelarse) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _cancelar(pedido),
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancelar pedido'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}
