import 'package:flutter/foundation.dart';

import '../entities/usuario.dart';

abstract class UsuarioRepository {
  /// Se llama cada vez que cambian los datos (login, logout, edición,
  /// o una sincronización en segundo plano con Supabase), para que el
  /// viewmodel pueda hacer notifyListeners().
  VoidCallback? alCambiar;

  /// Usuario con sesión iniciada en este momento (o `null`).
  Usuario? get usuarioActual;

  /// Si ya existe una sesión guardada (de una vez anterior), la
  /// recupera y llena [usuarioActual] sin pedir credenciales de nuevo.
  Future<Usuario?> recuperarSesion();

  Future<({Usuario? usuario, String? error})> iniciarSesion(
    String correo,
    String contrasena,
  );

  Future<String?> registrarUsuario({
    required String nombre,
    required String apellidos,
    required String correo,
    required String telefono,
    required String contrasena,
  });

  Future<void> cerrarSesion();

  /// Cambia la contraseña de la cuenta ya conectada, verificando primero
  /// que [contrasenaActual] sea correcta. Devuelve un mensaje de error, o
  /// `null` si salió bien.
  Future<String?> cambiarContrasena({
    required String contrasenaActual,
    required String contrasenaNueva,
  });

  /// Lista en caché (se llena con [cargarUsuarios]).
  List<Usuario> obtenerUsuarios();

  Future<void> cargarUsuarios();

  /// Actualiza los datos editables de un usuario existente (alta/edición
  /// desde administración o desde "Mi cuenta"). Devuelve `false` si el
  /// correo ya pertenece a otro usuario o si falla la actualización.
  bool actualizarUsuario(Usuario usuario);

  /// Activa o desactiva una cuenta. No se eliminan usuarios: se aplica
  /// baja lógica. Solo tiene efecto real si quien lo pide es
  /// administrador (se valida también del lado de la base de datos).
  void cambiarEstadoActivo(String id, bool activo);
}
