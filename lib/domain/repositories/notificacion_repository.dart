import 'package:flutter/foundation.dart';

import '../entities/notificacion.dart';

abstract class NotificacionRepository {
  VoidCallback? alCambiar;

  List<Notificacion> obtenerPara(String correo);

  Future<void> cargarNotificaciones();

  int contarNoLeidas(String correo);

  void marcarLeida(int id);

  Notificacion crear({
    required String correoDestinatario,
    required String titulo,
    required String mensaje,
    int? pedidoId,
  });

  /// Crea la misma notificación para cada administrador y operador
  /// registrado (para que el equipo se entere de pedidos nuevos,
  /// respuestas de cotización, etc., y no solo el cliente).
  Future<void> notificarAdministracion({
    required String titulo,
    required String mensaje,
    int? pedidoId,
  });
}
