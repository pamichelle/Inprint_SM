import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/cotizacion.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import 'cotizacion_view.dart';

class CotizacionesView extends StatelessWidget {
  final CotizacionesViewModel viewModel;
  final PedidosViewModel pedidosViewModel;

  /// Si se da, solo se muestran las cotizaciones de los pedidos de este
  /// correo (vista cliente). Si es `null`, se muestran todas
  /// (vista administración).
  final String? correoCliente;

  const CotizacionesView({
    super.key,
    required this.viewModel,
    required this.pedidosViewModel,
    this.correoCliente,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([viewModel, pedidosViewModel]),
      builder: (context, _) {
        var cotizaciones = viewModel.cotizaciones;

        if (correoCliente != null) {
          final correoLimpio = correoCliente!.trim().toLowerCase();
          cotizaciones = cotizaciones.where((c) {
            final pedido = pedidosViewModel.obtenerPorId(c.pedidoId);
            return pedido != null &&
                pedido.correoCliente.toLowerCase() == correoLimpio;
          }).toList();
        }

        cotizaciones = [...cotizaciones]
          ..sort((a, b) => b.fecha.compareTo(a.fecha));

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Cotizaciones',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: cotizaciones.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Todavía no hay cotizaciones registradas.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cotizaciones.length,
                  itemBuilder: (context, index) {
                    final cotizacion = cotizaciones[index];
                    final pedido =
                        pedidosViewModel.obtenerPorId(cotizacion.pedidoId);

                    if (pedido == null) {
                      return const SizedBox.shrink();
                    }

                    return Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE8E1E5)),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => CotizacionView(
                                viewModel: viewModel,
                                pedido: pedido,
                                esCliente: correoCliente != null,
                              ),
                            ),
                          );
                        },
                        leading: CircleAvatar(
                          backgroundColor:
                              AppTheme.morado.withValues(alpha: 0.12),
                          child: const Icon(
                            Icons.request_quote_outlined,
                            color: AppTheme.morado,
                          ),
                        ),
                        title: Text(
                          'Pedido #${pedido.numero}',
                          style:
                              const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '\$${cotizacion.precioEstimado.toStringAsFixed(2)} MXN · '
                            '${cotizacion.fecha.day}/${cotizacion.fecha.month}/${cotizacion.fecha.year}',
                          ),
                        ),
                        trailing: _EstadoChip(estado: cotizacion.estado),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _EstadoChip extends StatelessWidget {
  final EstadoCotizacion estado;

  const _EstadoChip({required this.estado});

  @override
  Widget build(BuildContext context) {
    late Color color;

    switch (estado) {
      case EstadoCotizacion.pendiente:
        color = AppTheme.amarillo;
        break;
      case EstadoCotizacion.aceptada:
        color = Colors.green;
        break;
      case EstadoCotizacion.rechazada:
        color = Colors.red;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        nombreEstadoCotizacion(estado),
        style: TextStyle(
          color: color == AppTheme.amarillo ? const Color(0xFF8A6700) : color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
