import 'package:flutter/foundation.dart';

import '../entities/cotizacion.dart';

abstract class CotizacionRepository {
  VoidCallback? alCambiar;

  List<Cotizacion> obtenerCotizaciones();

  Future<void> cargarCotizaciones();

  List<Cotizacion> obtenerPorPedido(int pedidoId);

  Cotizacion? obtenerUltimaPorPedido(int pedidoId);

  Future<Cotizacion> crearCotizacion({
    required int pedidoId,
    required double precioEstimado,
    required String observaciones,
  });

  /// Registra la respuesta del cliente. Una cotización aceptada no se
  /// edita: cualquier cambio posterior se registra como una nueva
  /// versión/revisión.
  void responder(int cotizacionId, EstadoCotizacion respuesta);
}
