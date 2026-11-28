import '../entities/usuario.dart';
import '../repositories/usuario_repository.dart';

class IniciarSesionUseCase {
  final UsuarioRepository _usuarioRepository;

  IniciarSesionUseCase(this._usuarioRepository);

  Future<({Usuario? usuario, String? error})> ejecutar(
    String correo,
    String contrasena,
  ) async {
    if (correo.trim().isEmpty || contrasena.isEmpty) {
      return (usuario: null, error: 'Completa todos los campos.');
    }

    return _usuarioRepository.iniciarSesion(correo, contrasena);
  }
}
