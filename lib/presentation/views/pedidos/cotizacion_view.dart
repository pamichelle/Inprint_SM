import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/cotizacion.dart';
import '../../../domain/entities/pedido.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';

class CotizacionView extends StatelessWidget {
  final CotizacionesViewModel viewModel;
  final Pedido pedido;
  final bool esCliente;

  const CotizacionView({
    super.key,
    required this.viewModel,
    required this.pedido,
    this.esCliente = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final cotizacion = viewModel.ultimaDePedido(pedido.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Cotización',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: cotizacion == null
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Todavía no hay una cotización para este pedido.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [AppTheme.rosa, AppTheme.morado],
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.request_quote_outlined,
                                color: Colors.white,
                                size: 42,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cotización v${cotizacion.version} · '
                                      'Pedido #${pedido.numero}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      nombreEstadoCotizacion(
                                        cotizacion.estado,
                                      ),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Text(
                          'Detalle del pedido',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.texto,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ...pedido.detalles.map(
                          (d) => Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFE8E1E5),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${d.servicio} · ${d.cantidad} piezas',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${d.tamano} · ${d.material} · ${d.acabado}',
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        if (cotizacion.observaciones.isNotEmpty) ...[
                          const Text(
                            'Observaciones',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(cotizacion.observaciones),
                          const SizedBox(height: 20),
                        ],
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFEAF3),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Precio estimado',
                                style: TextStyle(
                                  color: AppTheme.texto,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '\$${cotizacion.precioEstimado.toStringAsFixed(2)} MXN',
                                style: const TextStyle(
                                  color: AppTheme.rosa,
                                  fontSize: 30,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'El precio puede variar según el material, '
                                'el acabado y las especificaciones finales.',
                                style: TextStyle(
                                  color: Colors.black54,
                                  fontSize: 12,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        if (esCliente &&
                            cotizacion.estado ==
                                EstadoCotizacion.pendiente) ...[
                          ElevatedButton.icon(
                            onPressed: () {
                              viewModel.responder(
                                cotizacion: cotizacion,
                                pedido: pedido,
                                aceptar: true,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Aceptaste la cotización.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Aceptar cotización'),
                          ),
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              viewModel.responder(
                                cotizacion: cotizacion,
                                pedido: pedido,
                                aceptar: false,
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Rechazaste la cotización.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.cancel_outlined),
                            label: const Text('Rechazar'),
                            style: OutlinedButton.styleFrom(
                              minimumSize:
                                  const Size(double.infinity, 50),
                              foregroundColor: AppTheme.rosa,
                              side: const BorderSide(color: AppTheme.rosa),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ] else
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFFE8E1E5),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  cotizacion.estado ==
                                          EstadoCotizacion.aceptada
                                      ? Icons.check_circle
                                      : cotizacion.estado ==
                                              EstadoCotizacion.rechazada
                                          ? Icons.cancel
                                          : Icons.hourglass_empty,
                                  color: cotizacion.estado ==
                                          EstadoCotizacion.aceptada
                                      ? Colors.green
                                      : cotizacion.estado ==
                                              EstadoCotizacion.rechazada
                                          ? Colors.red
                                          : AppTheme.amarillo,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    nombreEstadoCotizacion(cotizacion.estado),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }
}
