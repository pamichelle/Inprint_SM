import 'package:flutter/foundation.dart';

import '../entities/servicio.dart';

abstract class ServicioRepository {
  VoidCallback? alCambiar;

  List<Servicio> obtenerServicios();

  Future<void> cargarServicios();

  Servicio agregarServicio({
    required String nombre,
    required String descripcion,
    required String unidad,
  });

  void editarServicio(Servicio servicio);

  /// Los servicios no se borran (podrían estar ligados a pedidos
  /// históricos); solo se desactivan para que no puedan seleccionarse
  /// en pedidos nuevos.
  void cambiarEstadoActivo(int id, bool activo);
}
