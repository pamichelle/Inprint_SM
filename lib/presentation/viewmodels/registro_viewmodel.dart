import 'package:flutter/material.dart';

import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';

class RegistroViewModel extends ChangeNotifier {
  final UsuarioRepository _usuarioRepository;

  RegistroViewModel(this._usuarioRepository) {
    _usuarioRepository.alCambiar = notifyListeners;
  }

  String nombre = '';
  String apellidos = '';
  String correo = '';
  String telefono = '';
  String contrasena = '';

  /// Toda cuenta que se crea desde el registro público queda como
  /// cliente; la base de datos lo garantiza aunque alguien manipule la
  /// app (ver trigger "manejar_nuevo_usuario" en supabase/esquema.sql).
  final RolUsuario rol = RolUsuario.cliente;

  String? error;
  bool cargando = false;
  bool registroExitoso = false;

  List<Usuario> get usuarios => _usuarioRepository.obtenerUsuarios();

  Future<void> cargarUsuarios() => _usuarioRepository.cargarUsuarios();

  void cambiarNombre(String valor) {
    nombre = valor;
    notifyListeners();
  }

  void cambiarApellidos(String valor) {
    apellidos = valor;
    notifyListeners();
  }

  void cambiarCorreo(String valor) {
    correo = valor;
    notifyListeners();
  }

  void cambiarTelefono(String valor) {
    telefono = valor;
    notifyListeners();
  }

  void cambiarContrasena(String valor) {
    contrasena = valor;
    notifyListeners();
  }

  Future<bool> registrar() async {
    error = null;
    registroExitoso = false;

    if (nombre.trim().isEmpty ||
        apellidos.trim().isEmpty ||
        correo.trim().isEmpty ||
        telefono.trim().isEmpty ||
        contrasena.isEmpty) {
      error = 'Completa todos los campos.';
      notifyListeners();
      return false;
    }

    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo.trim())) {
      error = 'Ingresa un correo válido.';
      notifyListeners();
      return false;
    }

    if (!RegExp(r'^\d{10}$').hasMatch(telefono.trim())) {
      error = 'Ingresa un teléfono válido (10 dígitos).';
      notifyListeners();
      return false;
    }

    if (contrasena.length < 6) {
      error = 'La contraseña debe tener al menos 6 caracteres.';
      notifyListeners();
      return false;
    }

    cargando = true;
    notifyListeners();

    final errorRegistro = await _usuarioRepository.registrarUsuario(
      nombre: nombre.trim(),
      apellidos: apellidos.trim(),
      correo: correo.trim().toLowerCase(),
      telefono: telefono.trim(),
      contrasena: contrasena,
    );

    cargando = false;

    if (errorRegistro != null) {
      error = errorRegistro;
      notifyListeners();
      return false;
    }

    registroExitoso = true;
    notifyListeners();
    return true;
  }

  // ---- Administración de usuarios (pantalla "Usuarios") ----

  List<Usuario> buscarUsuarios({
    String texto = '',
    RolUsuario? rolFiltro,
    bool? activoFiltro,
  }) {
    final textoLimpio = texto.trim().toLowerCase();

    return usuarios.where((usuario) {
      final coincideTexto = textoLimpio.isEmpty ||
          usuario.nombreCompleto.toLowerCase().contains(textoLimpio) ||
          usuario.correo.toLowerCase().contains(textoLimpio);

      final coincideRol = rolFiltro == null || usuario.rol == rolFiltro;

      final coincideActivo =
          activoFiltro == null || usuario.activo == activoFiltro;

      return coincideTexto && coincideRol && coincideActivo;
    }).toList();
  }

  /// Edición de un usuario ya existente desde administración (nombre,
  /// apellidos, teléfono, rol, activo). Por seguridad, un administrador
  /// NO puede dar de alta cuentas nuevas con contraseña desde aquí: las
  /// cuentas se crean solas en el registro público (siempre como
  /// cliente) y un administrador solo puede subirles el rol después.
  String? guardarUsuarioAdmin({
    required Usuario usuarioExistente,
    required String nombre,
    required String apellidos,
    required String correo,
    required String telefono,
    required RolUsuario rol,
    required bool activo,
  }) {
    if (nombre.trim().isEmpty || apellidos.trim().isEmpty) {
      return 'Completa nombre y apellidos.';
    }

    final actualizado = usuarioExistente.copyWith(
      nombre: nombre.trim(),
      apellidos: apellidos.trim(),
      telefono: telefono.trim(),
      rol: rol,
      activo: activo,
    );

    final guardado = _usuarioRepository.actualizarUsuario(actualizado);
    return guardado ? null : 'No se pudo actualizar el usuario.';
  }

  void cambiarEstadoActivo(String id, bool activo) {
    _usuarioRepository.cambiarEstadoActivo(id, activo);
  }

  /// Actualiza los datos del propio perfil ("Mi cuenta").
  Usuario? actualizarPerfilPropio(
    Usuario usuario, {
    required String nombre,
    required String apellidos,
    required String telefono,
  }) {
    if (nombre.trim().isEmpty) {
      error = 'Ingresa tu nombre.';
      notifyListeners();
      return null;
    }

    final actualizado = usuario.copyWith(
      nombre: nombre.trim(),
      apellidos: apellidos.trim(),
      telefono: telefono.trim(),
    );

    final guardado = _usuarioRepository.actualizarUsuario(actualizado);

    if (!guardado) {
      error = 'No se pudo actualizar tu cuenta.';
      notifyListeners();
      return null;
    }

    return actualizado;
  }

  /// Cambia la contraseña de la cuenta propia desde "Mi cuenta", sin
  /// necesidad de pasar por el flujo de "olvidé mi contraseña".
  Future<String?> cambiarContrasenaPropia({
    required String actual,
    required String nueva,
    required String confirmar,
  }) async {
    if (actual.isEmpty || nueva.isEmpty) {
      return 'Completa todos los campos.';
    }

    if (nueva.length < 6) {
      return 'La contraseña nueva debe tener al menos 6 caracteres.';
    }

    if (nueva != confirmar) {
      return 'Las contraseñas nuevas no coinciden.';
    }

    return _usuarioRepository.cambiarContrasena(
      contrasenaActual: actual,
      contrasenaNueva: nueva,
    );
  }
}
