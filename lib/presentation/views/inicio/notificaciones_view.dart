import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/notificacion.dart';
import '../../viewmodels/notificaciones_viewmodel.dart';
import '../pedidos/pedido_detalle_view.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';

class NotificacionesView extends StatelessWidget {
  final NotificacionesViewModel viewModel;
  final PedidosViewModel pedidosViewModel;
  final CotizacionesViewModel cotizacionesViewModel;
  final String correoUsuario;
  final bool esCliente;

  const NotificacionesView({
    super.key,
    required this.viewModel,
    required this.pedidosViewModel,
    required this.cotizacionesViewModel,
    required this.correoUsuario,
    this.esCliente = true,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: viewModel,
      builder: (context, _) {
        final notificaciones = viewModel.paraUsuario(correoUsuario);

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Notificaciones',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: SafeArea(
            child: notificaciones.isEmpty
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: const [
                      SizedBox(height: 40),
                      Icon(
                        Icons.notifications_none_rounded,
                        size: 70,
                        color: Colors.grey,
                      ),
                      SizedBox(height: 16),
                      Text(
                        'No tienes notificaciones por el momento.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.black54),
                      ),
                    ],
                  )
                : ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      const Text(
                        'Mantente al tanto',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.texto,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Aquí encontrarás las novedades de tus pedidos.',
                        style: TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 22),
                      ...notificaciones.map((notificacion) {
                        return _TarjetaNotificacion(
                          notificacion: notificacion,
                          onTap: () {
                            viewModel.marcarLeida(notificacion.id);

                            if (notificacion.pedidoId != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PedidoDetalleView(
                                    pedidosViewModel: pedidosViewModel,
                                    cotizacionesViewModel:
                                        cotizacionesViewModel,
                                    pedidoId: notificacion.pedidoId!,
                                    esCliente: esCliente,
                                    puedeGestionar: !esCliente,
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      }),
                    ],
                  ),
          ),
        );
      },
    );
  }
}

class _TarjetaNotificacion extends StatelessWidget {
  final Notificacion notificacion;
  final VoidCallback onTap;

  const _TarjetaNotificacion({
    required this.notificacion,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: notificacion.leida
                  ? const Color(0xFFE8E1E5)
                  : AppTheme.rosa,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.rosa.withValues(alpha: 0.13),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.notifications_outlined,
                  color: AppTheme.rosa,
                  size: 25,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notificacion.titulo,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.texto,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      notificacion.mensaje,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.4,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${notificacion.fecha.day}/${notificacion.fecha.month}/'
                      '${notificacion.fecha.year} · '
                      '${notificacion.fecha.hour.toString().padLeft(2, '0')}:'
                      '${notificacion.fecha.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
              if (!notificacion.leida)
                Container(
                  width: 10,
                  height: 10,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: const BoxDecoration(
                    color: AppTheme.rosa,
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
