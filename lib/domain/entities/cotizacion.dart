enum EstadoCotizacion {
  pendiente,
  aceptada,
  rechazada,
}

class Cotizacion {
  final int id;
  final int pedidoId;
  final DateTime fecha;
  final double precioEstimado;
  final String observaciones;
  final EstadoCotizacion estado;

  /// Número de revisión: una cotización aceptada no se edita; cualquier
  /// cambio se registra como una nueva versión.
  final int version;

  const Cotizacion({
    required this.id,
    required this.pedidoId,
    required this.fecha,
    required this.precioEstimado,
    this.observaciones = '',
    this.estado = EstadoCotizacion.pendiente,
    this.version = 1,
  });

  Cotizacion copyWith({
    EstadoCotizacion? estado,
  }) {
    return Cotizacion(
      id: id,
      pedidoId: pedidoId,
      fecha: fecha,
      precioEstimado: precioEstimado,
      observaciones: observaciones,
      estado: estado ?? this.estado,
      version: version,
    );
  }

  factory Cotizacion.desdeFila(Map<String, dynamic> fila) {
    return Cotizacion(
      id: (fila['id'] as num).toInt(),
      pedidoId: (fila['pedido_id'] as num).toInt(),
      fecha: fila['fecha'] != null
          ? DateTime.parse(fila['fecha'] as String)
          : DateTime.now(),
      precioEstimado: (fila['precio_estimado'] as num).toDouble(),
      observaciones: fila['observaciones'] as String? ?? '',
      estado: EstadoCotizacion.values.firstWhere(
        (e) => e.name == fila['estado'],
        orElse: () => EstadoCotizacion.pendiente,
      ),
      version: (fila['version'] as num?)?.toInt() ?? 1,
    );
  }
}

String nombreEstadoCotizacion(EstadoCotizacion estado) {
  switch (estado) {
    case EstadoCotizacion.pendiente:
      return 'Pendiente de respuesta';
    case EstadoCotizacion.aceptada:
      return 'Aceptada';
    case EstadoCotizacion.rechazada:
      return 'Rechazada';
  }
}
