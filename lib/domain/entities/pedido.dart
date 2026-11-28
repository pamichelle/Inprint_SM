import 'detalle_pedido.dart';
import 'archivo_adjunto.dart';

enum EstadoPedido {
  pendiente,
  enProceso,
  terminado,
  entregado,
  cancelado,
}

class Pedido {
  final int id;

  /// Número de pedido visible para el cliente, p. ej. "0001".
  final String numero;

  final String nombreCliente;
  final String correoCliente;

  /// Mantiene compatibilidad con la versión anterior (un solo servicio).
  final String servicio;
  final String descripcion;

  final String comentarios;
  final DateTime fecha;
  final DateTime? fechaEntregaDeseada;

  EstadoPedido estado;

  List<DetallePedido> detalles;
  final List<ArchivoAdjunto> archivos;

  /// Precio aprobado por una cotización aceptada. Mientras sea `null`,
  /// el total se calcula a partir de los precios unitarios (si los
  /// hubiera) de cada detalle.
  double? totalAprobado;

  Pedido({
    required this.id,
    required this.numero,
    required this.nombreCliente,
    this.correoCliente = '',
    required this.servicio,
    required this.descripcion,
    this.comentarios = '',
    required this.fecha,
    this.fechaEntregaDeseada,
    this.estado = EstadoPedido.pendiente,
    List<DetallePedido>? detalles,
    List<ArchivoAdjunto>? archivos,
    this.totalAprobado,
  })  : detalles = detalles ?? [],
        archivos = archivos ?? [];

  /// Total calculado a partir de los detalles y precios aprobados en la
  /// cotización (0 si todavía no hay precio unitario definido ni
  /// cotización aceptada). Evita mantener valores contradictorios: hay
  /// un único origen (la cotización aceptada, si existe).
  double get total =>
      totalAprobado ??
      detalles.fold(0, (suma, detalle) => suma + detalle.subtotal);

  /// Solo se puede cancelar mientras el pedido no ha iniciado producción
  /// ni ha sido entregado.
  bool get puedeCancelarse =>
      estado == EstadoPedido.pendiente || estado == EstadoPedido.enProceso;

  factory Pedido.desdeFila(Map<String, dynamic> fila) {
    return Pedido(
      id: (fila['id'] as num).toInt(),
      numero: fila['numero'] as String? ?? '',
      nombreCliente: fila['nombre_cliente'] as String? ?? '',
      correoCliente: fila['correo_cliente'] as String? ?? '',
      servicio: fila['servicio'] as String? ?? '',
      descripcion: fila['descripcion'] as String? ?? '',
      comentarios: fila['comentarios'] as String? ?? '',
      fecha: fila['fecha'] != null
          ? DateTime.parse(fila['fecha'] as String)
          : DateTime.now(),
      fechaEntregaDeseada: fila['fecha_entrega_deseada'] != null
          ? DateTime.parse(fila['fecha_entrega_deseada'] as String)
          : null,
      estado: EstadoPedido.values.firstWhere(
        (e) => e.name == fila['estado'],
        orElse: () => EstadoPedido.pendiente,
      ),
      detalles: (fila['detalles'] as List? ?? [])
          .map((d) => DetallePedido.desdeJson(d as Map<String, dynamic>))
          .toList(),
      archivos: (fila['archivos'] as List? ?? [])
          .map((a) => ArchivoAdjunto.desdeJson(a as Map<String, dynamic>))
          .toList(),
      totalAprobado: (fila['total_aprobado'] as num?)?.toDouble(),
    );
  }
}
