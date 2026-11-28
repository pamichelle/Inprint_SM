import 'package:flutter/foundation.dart';

import '../entities/rol.dart';

abstract class RolRepository {
  VoidCallback? alCambiar;

  List<Rol> obtenerRoles();

  Future<void> cargarRoles();

  void editarRol(Rol rol);
}
