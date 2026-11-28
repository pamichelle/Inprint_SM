import 'package:flutter/material.dart';

import '../../domain/entities/cotizacion.dart';
import '../../domain/entities/pedido.dart';
import '../../domain/repositories/cotizacion_repository.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../../domain/repositories/notificacion_repository.dart';

class CotizacionesViewModel extends ChangeNotifier {
  final CotizacionRepository _cotizacionRepository;
  final PedidoRepository _pedidoRepository;
  final NotificacionRepository? _notificacionRepository;

  CotizacionesViewModel(
    this._cotizacionRepository,
    this._pedidoRepository, [
    this._notificacionRepository,
  ]) {
    _cotizacionRepository.alCambiar = notifyListeners;
  }

  String? error;

  List<Cotizacion> get cotizaciones =>
      _cotizacionRepository.obtenerCotizaciones();

  Future<void> cargarCotizaciones() =>
      _cotizacionRepository.cargarCotizaciones();

  List<Cotizacion> cotizacionesDePedido(int pedidoId) =>
      _cotizacionRepository.obtenerPorPedido(pedidoId);

  Cotizacion? ultimaDePedido(int pedidoId) =>
      _cotizacionRepository.obtenerUltimaPorPedido(pedidoId);

  List<Cotizacion> cotizacionesPendientesDeCliente(String correo) {
    final correoLimpio = correo.trim().toLowerCase();

    return cotizaciones.where((c) {
      if (c.estado != EstadoCotizacion.pendiente) return false;
      final pedido = _pedidoRepository.obtenerPorId(c.pedidoId);
      return pedido != null &&
          pedido.correoCliente.toLowerCase() == correoLimpio;
    }).toList();
  }

  Future<bool> crearCotizacion({
    required Pedido pedido,
    required double precioEstimado,
    required String observaciones,
  }) async {
    error = null;

    if (precioEstimado <= 0) {
      error = 'Ingresa un precio estimado válido.';
      notifyListeners();
      return false;
    }

    await _cotizacionRepository.crearCotizacion(
      pedidoId: pedido.id,
      precioEstimado: precioEstimado,
      observaciones: observaciones,
    );

    _notificacionRepository?.crear(
      correoDestinatario: pedido.correoCliente,
      titulo: 'Cotización disponible',
      mensaje:
          'Ya puedes revisar la cotización de tu pedido #${pedido.numero}.',
      pedidoId: pedido.id,
    );

    return true;
  }

  void responder({
    required Cotizacion cotizacion,
    required Pedido pedido,
    required bool aceptar,
  }) {
    _cotizacionRepository.responder(
      cotizacion.id,
      aceptar ? EstadoCotizacion.aceptada : EstadoCotizacion.rechazada,
    );

    if (aceptar) {
      _pedidoRepository.aplicarTotalAprobado(
        pedido.id,
        cotizacion.precioEstimado,
      );
    }

    _notificacionRepository?.notificarAdministracion(
      titulo: aceptar ? 'Cotización aceptada' : 'Cotización rechazada',
      mensaje: aceptar
          ? 'El cliente aceptó la cotización del pedido #${pedido.numero}.'
          : 'El cliente rechazó la cotización del pedido #${pedido.numero}.',
      pedidoId: pedido.id,
    );
  }
}
