import 'package:flutter/material.dart';

import '../../domain/entities/notificacion.dart';
import '../../domain/repositories/notificacion_repository.dart';

class NotificacionesViewModel extends ChangeNotifier {
  final NotificacionRepository _notificacionRepository;

  NotificacionesViewModel(this._notificacionRepository) {
    _notificacionRepository.alCambiar = notifyListeners;
  }

  List<Notificacion> paraUsuario(String correo) =>
      _notificacionRepository.obtenerPara(correo);

  Future<void> cargarNotificaciones() =>
      _notificacionRepository.cargarNotificaciones();

  int noLeidas(String correo) =>
      _notificacionRepository.contarNoLeidas(correo);

  void marcarLeida(int id) {
    _notificacionRepository.marcarLeida(id);
  }
}
