class Notificacion {
  final int id;
  final String correoDestinatario;
  final String titulo;
  final String mensaje;
  final DateTime fecha;
  final bool leida;
  final int? pedidoId;

  const Notificacion({
    required this.id,
    required this.correoDestinatario,
    required this.titulo,
    required this.mensaje,
    required this.fecha,
    this.leida = false,
    this.pedidoId,
  });

  Notificacion marcarLeida() {
    return Notificacion(
      id: id,
      correoDestinatario: correoDestinatario,
      titulo: titulo,
      mensaje: mensaje,
      fecha: fecha,
      leida: true,
      pedidoId: pedidoId,
    );
  }

  factory Notificacion.desdeFila(Map<String, dynamic> fila) {
    return Notificacion(
      id: (fila['id'] as num).toInt(),
      correoDestinatario: fila['correo_destinatario'] as String? ?? '',
      titulo: fila['titulo'] as String? ?? '',
      mensaje: fila['mensaje'] as String? ?? '',
      fecha: fila['fecha'] != null
          ? DateTime.parse(fila['fecha'] as String)
          : DateTime.now(),
      leida: fila['leida'] as bool? ?? false,
      pedidoId: (fila['pedido_id'] as num?)?.toInt(),
    );
  }
}
