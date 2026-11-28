import 'package:flutter/material.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';
import '../../domain/usecases/iniciar_sesion_usecase.dart';

class LoginViewModel extends ChangeNotifier {
  final IniciarSesionUseCase _iniciarSesionUseCase;
  final UsuarioRepository _usuarioRepository;

  LoginViewModel(this._iniciarSesionUseCase, this._usuarioRepository) {
    _usuarioRepository.alCambiar = notifyListeners;
  }

  String correo = '';
  String contrasena = '';
  String? error;
  bool cargando = false;
  bool ocultarContrasena = true;

  Usuario? get usuarioAutenticado => _usuarioRepository.usuarioActual;

  void cambiarCorreo(String valor) {
    correo = valor;
    error = null;
    notifyListeners();
  }

  void cambiarContrasena(String valor) {
    contrasena = valor;
    error = null;
    notifyListeners();
  }

  void cambiarVisibilidadContrasena() {
    ocultarContrasena = !ocultarContrasena;
    notifyListeners();
  }

  /// Si ya había una sesión activa (de una vez anterior), la recupera.
  Future<Usuario?> recuperarSesion() async {
    return _usuarioRepository.recuperarSesion();
  }

  Future<bool> iniciarSesion() async {
    if (correo.trim().isEmpty || contrasena.isEmpty) {
      error = 'Completa todos los campos.';
      notifyListeners();
      return false;
    }

    cargando = true;
    error = null;
    notifyListeners();

    final resultado = await _iniciarSesionUseCase.ejecutar(
      correo,
      contrasena,
    );

    cargando = false;

    if (resultado.usuario == null) {
      error = resultado.error ?? 'Correo o contraseña incorrectos.';
      notifyListeners();
      return false;
    }

    notifyListeners();
    return true;
  }

  Future<void> cerrarSesion() async {
    await _usuarioRepository.cerrarSesion();
  }

  /// Refresca el usuario autenticado en memoria, por ejemplo tras editar
  /// "Mi cuenta", para que el resto de la sesión muestre los datos
  /// actualizados sin pedir iniciar sesión de nuevo.
  void actualizarUsuarioActual(Usuario usuario) {
    notifyListeners();
  }
}
