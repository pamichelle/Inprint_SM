import 'package:flutter/foundation.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/rol.dart';
import '../../domain/repositories/rol_repository.dart';

class RolRepositoryImpl implements RolRepository {
  @override
  VoidCallback? alCambiar;

  List<Rol> _roles = [];

  @override
  List<Rol> obtenerRoles() => List.unmodifiable(_roles);

  @override
  Future<void> cargarRoles() async {
    final filas = await supabase.from('roles').select().order('id');
    _roles = filas.map((f) => Rol.desdeFila(f)).toList();
    alCambiar?.call();
  }

  @override
  void editarRol(Rol rol) {
    final indice = _roles.indexWhere((r) => r.id == rol.id);
    if (indice != -1) {
      _roles[indice] = rol;
    }
    alCambiar?.call();

    supabase
        .from('roles')
        .update({
          'nombre_visible': rol.etiqueta,
          'descripcion': rol.descripcion,
        })
        .eq('id', rol.id)
        .catchError((_) => <Map<String, dynamic>>[]);
  }
}
