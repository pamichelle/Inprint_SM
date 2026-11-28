import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../domain/entities/pedido.dart';
import '../../domain/entities/detalle_pedido.dart';
import '../../domain/entities/archivo_adjunto.dart';
import '../../domain/repositories/pedido_repository.dart';
import '../../domain/repositories/notificacion_repository.dart';

class PedidosViewModel extends ChangeNotifier {
  final PedidoRepository _pedidoRepository;
  final NotificacionRepository? _notificacionRepository;

  PedidosViewModel(
    this._pedidoRepository, [
    this._notificacionRepository,
  ]) {
    _pedidoRepository.alCambiar = notifyListeners;
  }

  List<Pedido> get pedidos => _pedidoRepository.obtenerPedidos();

  Future<void> cargarPedidos() => _pedidoRepository.cargarPedidos();

  Pedido? obtenerPorId(int id) => _pedidoRepository.obtenerPorId(id);

  List<Pedido> pedidosDeCliente(String correo) {
    final correoLimpio = correo.trim().toLowerCase();
    return pedidos
        .where((p) => p.correoCliente.toLowerCase() == correoLimpio)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  Future<Pedido> agregarPedido({
    required String nombreCliente,
    required String correoCliente,
    required List<DetallePedido> detalles,
    String comentarios = '',
    DateTime? fechaEntregaDeseada,
  }) async {
    final pedido = await _pedidoRepository.agregarPedido(
      nombreCliente: nombreCliente,
      correoCliente: correoCliente,
      detalles: detalles,
      comentarios: comentarios,
      fechaEntregaDeseada: fechaEntregaDeseada,
    );

    _notificacionRepository?.crear(
      correoDestinatario: correoCliente,
      titulo: 'Pedido recibido',
      mensaje:
          'Tu pedido #${pedido.numero} fue registrado y está en revisión.',
      pedidoId: pedido.id,
    );

    _notificacionRepository?.notificarAdministracion(
      titulo: 'Nuevo pedido',
      mensaje: 'Nuevo pedido #${pedido.numero} de $nombreCliente.',
      pedidoId: pedido.id,
    );

    return pedido;
  }

  void cambiarEstado(int id, EstadoPedido nuevoEstado) {
    _pedidoRepository.cambiarEstado(id, nuevoEstado);

    final pedido = obtenerPorId(id);

    if (pedido != null && _notificacionRepository != null) {
      _notificacionRepository.crear(
        correoDestinatario: pedido.correoCliente,
        titulo: 'Actualización de tu pedido',
        mensaje:
            'Tu pedido #${pedido.numero} ahora está "${_nombreEstado(nuevoEstado)}".',
        pedidoId: pedido.id,
      );
    }
  }

  bool cancelarPedido(int id) {
    return _pedidoRepository.cancelarPedido(id);
  }

  void agregarArchivo(int pedidoId, String nombreArchivo, String tipo) {
    final archivo = ArchivoAdjunto(
      id: DateTime.now().microsecondsSinceEpoch,
      nombre: nombreArchivo,
      tipo: tipo,
      fechaCarga: DateTime.now(),
    );

    _pedidoRepository.agregarArchivo(pedidoId, archivo);
  }

  /// Sube un archivo real (sus bytes) a Supabase Storage, validando el
  /// tamaño máximo. Devuelve un mensaje de error, o `null` si salió bien.
  Future<String?> subirArchivo({
    required int pedidoId,
    required String nombre,
    required Uint8List bytes,
  }) {
    return _pedidoRepository.subirArchivo(
      pedidoId: pedidoId,
      nombre: nombre,
      bytes: bytes,
    );
  }

  void aplicarTotalAprobado(int pedidoId, double total) {
    _pedidoRepository.aplicarTotalAprobado(pedidoId, total);
  }

  String _nombreEstado(EstadoPedido estado) {
    switch (estado) {
      case EstadoPedido.pendiente:
        return 'pendiente';
      case EstadoPedido.enProceso:
        return 'en producción';
      case EstadoPedido.terminado:
        return 'terminado';
      case EstadoPedido.entregado:
        return 'entregado';
      case EstadoPedido.cancelado:
        return 'cancelado';
    }
  }
}
