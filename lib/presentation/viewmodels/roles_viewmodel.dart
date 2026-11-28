import 'package:flutter/material.dart';

import '../../domain/entities/rol.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/rol_repository.dart';
import '../../domain/repositories/usuario_repository.dart';

class RolesViewModel extends ChangeNotifier {
  final RolRepository _rolRepository;
  final UsuarioRepository _usuarioRepository;

  RolesViewModel(this._rolRepository, this._usuarioRepository) {
    _rolRepository.alCambiar = notifyListeners;
  }

  String busqueda = '';
  String? error;

  List<Rol> get roles {
    final texto = busqueda.trim().toLowerCase();

    return _rolRepository.obtenerRoles().where((rol) {
      return rol.etiqueta.toLowerCase().contains(texto) ||
          rol.descripcion.toLowerCase().contains(texto);
    }).toList();
  }

  Future<void> cargarRoles() => _rolRepository.cargarRoles();

  /// La etiqueta (nombre visible) que corresponde a un [RolUsuario], ya
  /// con la personalización que haya hecho la administración. Si todavía
  /// no se han cargado los roles, regresa el nombre por defecto.
  String etiquetaDe(RolUsuario rolUsuario) {
    final roles = _rolRepository.obtenerRoles();

    for (final rol in roles) {
      if (rol.nombre.toLowerCase() == rolUsuario.name) {
        return rol.etiqueta;
      }
    }

    return nombreRol(rolUsuario);
  }

  /// Cuenta cuántos usuarios tienen asignado un rol fijo.
  int usuariosAsociados(Rol rol) {
    final rolUsuario = RolUsuario.values.firstWhere(
      (r) => r.name == rol.nombre.toLowerCase(),
      orElse: () => RolUsuario.cliente,
    );

    return _usuarioRepository
        .obtenerUsuarios()
        .where((u) => u.rol == rolUsuario)
        .length;
  }

  void buscar(String texto) {
    busqueda = texto;
    notifyListeners();
  }

  void editarRol(Rol rol, {required String etiqueta, required String descripcion}) {
    if (etiqueta.trim().isEmpty) {
      return;
    }

    _rolRepository.editarRol(
      rol.copyWith(
        etiqueta: etiqueta.trim(),
        descripcion: descripcion.trim(),
      ),
    );
  }
}
