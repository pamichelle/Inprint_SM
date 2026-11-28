
import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../domain/entities/pedido.dart';
import '../../viewmodels/pedidos_viewmodel.dart';
import '../../viewmodels/cotizaciones_viewmodel.dart';
import 'pedido_detalle_view.dart';

class PedidosView extends StatefulWidget {
  final PedidosViewModel viewModel;
  final CotizacionesViewModel cotizacionesViewModel;
  final bool soloCliente;
  final String? correoCliente;
  final EstadoPedido? estadoFiltro;

  const PedidosView({
    super.key,
    required this.viewModel,
    required this.cotizacionesViewModel,
    this.soloCliente = false,
    this.correoCliente,
    this.estadoFiltro,
  });

  @override
  State<PedidosView> createState() => _PedidosViewState();
}

class _PedidosViewState extends State<PedidosView> {
  EstadoPedido? _estadoFiltro;
  DateTimeRange? _rangoFechas;

  @override
  void initState() {
    super.initState();
    _estadoFiltro = widget.estadoFiltro;
  }

  Future<void> _elegirRango() async {
    final rango = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _rangoFechas,
    );

    if (rango != null) {
      setState(() => _rangoFechas = rango);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.viewModel,
      builder: (context, child) {
        var pedidos = widget.soloCliente && widget.correoCliente != null
            ? widget.viewModel.pedidosDeCliente(widget.correoCliente!)
            : widget.viewModel.pedidos;

        if (_estadoFiltro != null) {
          pedidos =
              pedidos.where((p) => p.estado == _estadoFiltro).toList();
        }

        if (_rangoFechas != null) {
          pedidos = pedidos.where((p) {
            final fecha = DateTime(
              p.fecha.year,
              p.fecha.month,
              p.fecha.day,
            );
            return !fecha.isBefore(_rangoFechas!.start) &&
                !fecha.isAfter(_rangoFechas!.end);
          }).toList();
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Pedidos'),
            actions: [
              IconButton(
                tooltip: 'Filtrar por fecha',
                onPressed: _elegirRango,
                icon: Icon(
                  Icons.event_outlined,
                  color: _rangoFechas != null ? AppTheme.rosa : null,
                ),
              ),
              if (_rangoFechas != null)
                IconButton(
                  tooltip: 'Quitar filtro de fecha',
                  onPressed: () => setState(() => _rangoFechas = null),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _chipEstado(null, 'Todos'),
                      _chipEstado(EstadoPedido.pendiente, 'Pendientes'),
                      _chipEstado(EstadoPedido.enProceso, 'En proceso'),
                      _chipEstado(EstadoPedido.terminado, 'Terminados'),
                      _chipEstado(EstadoPedido.entregado, 'Entregados'),
                      _chipEstado(EstadoPedido.cancelado, 'Cancelados'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: pedidos.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 76,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'No hay pedidos todavía',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Cuando se registre un pedido, aparecerá aquí.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: pedidos.length,
                        itemBuilder: (context, index) {
                          final pedido = pedidos[index];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                color: Color(0xFFE8E1E5),
                              ),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => PedidoDetalleView(
                                      pedidosViewModel: widget.viewModel,
                                      cotizacionesViewModel:
                                          widget.cotizacionesViewModel,
                                      pedidoId: pedido.id,
                                      esCliente: widget.soloCliente,
                                      puedeGestionar: !widget.soloCliente,
                                    ),
                                  ),
                                );
                              },
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFFFE1EF),
                                child: Icon(
                                  Icons.print_outlined,
                                  color: Color(0xFFEE1A80),
                                ),
                              ),
                              title: Text(
                                'Pedido #${pedido.numero} · ${pedido.servicio}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    if (!widget.soloCliente)
                                      Text('Cliente: ${pedido.nombreCliente}'),
                                    Text(
                                      'Fecha: ${pedido.fecha.day}/'
                                      '${pedido.fecha.month}/'
                                      '${pedido.fecha.year}'
                                      '${pedido.fechaEntregaDeseada != null ? ' · Entrega: ${pedido.fechaEntregaDeseada!.day}/${pedido.fechaEntregaDeseada!.month}/${pedido.fechaEntregaDeseada!.year}' : ''}',
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        _EstadoEtiqueta(estado: pedido.estado),
                                        const Spacer(),
                                        Text(
                                          '\$${pedido.total.toStringAsFixed(2)} MXN',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppTheme.rosa,
                                          ),
                                        ),
                                      ],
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
        );
      },
    );
  }

  Widget _chipEstado(EstadoPedido? estado, String etiqueta) {
    final seleccionado = _estadoFiltro == estado;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(etiqueta),
        selected: seleccionado,
        onSelected: (_) => setState(() => _estadoFiltro = estado),
        selectedColor: AppTheme.rosa.withValues(alpha: 0.18),
      ),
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

class _EstadoEtiqueta extends StatelessWidget {
  final EstadoPedido estado;

  const _EstadoEtiqueta({required this.estado});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: estado == EstadoPedido.entregado
            ? const Color(0xFFDDF5E5)
            : estado == EstadoPedido.enProceso
                ? const Color(0xFFDDF0FF)
                : estado == EstadoPedido.terminado
                    ? const Color(0xFFFFF0C2)
                    : estado == EstadoPedido.cancelado
                        ? const Color(0xFFF1F1F1)
                        : const Color(0xFFFFE1EF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _nombreEstado(estado),
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
