import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/usuario.dart';
import '../../domain/repositories/usuario_repository.dart';

class UsuarioRepositoryImpl implements UsuarioRepository {
  @override
  VoidCallback? alCambiar;

  Usuario? _usuarioActual;
  List<Usuario> _usuarios = [];

  @override
  Usuario? get usuarioActual => _usuarioActual;

  /// Traduce los mensajes más comunes de Supabase Auth al español, para
  /// que la persona entienda qué pasó sin ver texto en inglés.
  String _mensajeDeErrorLogin(String mensajeOriginal) {
    final m = mensajeOriginal.toLowerCase();

    if (m.contains('email not confirmed')) {
      return 'Todavía no confirmas tu correo. Revisa tu bandeja de '
          'entrada (y spam) y da clic en el link de confirmación antes '
          'de iniciar sesión.';
    }
    if (m.contains('invalid login credentials')) {
      return 'Correo o contraseña incorrectos.';
    }
    if (m.contains('user not found')) {
      return 'No existe una cuenta con ese correo.';
    }
    if (m.contains('too many requests') || m.contains('rate limit')) {
      return 'Hiciste demasiados intentos. Espera un momento e '
          'intenta de nuevo.';
    }

    return mensajeOriginal;
  }

  Future<Usuario?> _cargarPerfilDe(String id) async {
    final fila = await supabase
        .from('perfiles')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (fila == null) return null;

    return Usuario.desdeFila(fila);
  }

  @override
  Future<Usuario?> recuperarSesion() async {
    final sesion = supabase.auth.currentSession;

    if (sesion == null) {
      return null;
    }

    try {
      _usuarioActual = await _cargarPerfilDe(sesion.user.id);
      alCambiar?.call();
      return _usuarioActual;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<({Usuario? usuario, String? error})> iniciarSesion(
    String correo,
    String contrasena,
  ) async {
    try {
      final respuesta = await supabase.auth.signInWithPassword(
        email: correo.trim(),
        password: contrasena,
      );

      final usuarioAuth = respuesta.user;

      if (usuarioAuth == null) {
        return (usuario: null, error: 'Correo o contraseña incorrectos.');
      }

      final usuario = await _cargarPerfilDe(usuarioAuth.id);

      if (usuario == null) {
        return (
          usuario: null,
          error: 'No se encontró tu perfil. Contacta a un administrador.',
        );
      }

      if (!usuario.activo) {
        await supabase.auth.signOut();
        return (
          usuario: null,
          error: 'Esta cuenta está desactivada. Contacta a un administrador.',
        );
      }

      _usuarioActual = usuario;
      alCambiar?.call();
      return (usuario: usuario, error: null);
    } on AuthException catch (e) {
      return (usuario: null, error: _mensajeDeErrorLogin(e.message));
    } catch (_) {
      return (
        usuario: null,
        error: 'No se pudo conectar. Revisa tu internet e intenta de nuevo.',
      );
    }
  }

  @override
  Future<String?> registrarUsuario({
    required String nombre,
    required String apellidos,
    required String correo,
    required String telefono,
    required String contrasena,
  }) async {
    try {
      final respuesta = await supabase.auth.signUp(
        email: correo.trim(),
        password: contrasena,
        data: {
          'nombre': nombre.trim(),
          'apellidos': apellidos.trim(),
          'telefono': telefono.trim(),
        },
      );

      if (respuesta.user == null) {
        return 'No se pudo crear la cuenta. Intenta de nuevo.';
      }

      // El trigger de la base de datos ya creó la fila en "perfiles" con
      // rol 'cliente' automáticamente (ver supabase/esquema.sql).
      if (respuesta.session != null) {
        _usuarioActual = await _cargarPerfilDe(respuesta.user!.id);
        alCambiar?.call();
      }

      return null;
    } on AuthException catch (e) {
      if (e.message.toLowerCase().contains('already') ||
          e.message.toLowerCase().contains('registrad')) {
        return 'Ya existe una cuenta con ese correo.';
      }
      return e.message;
    } catch (_) {
      return 'No se pudo conectar. Revisa tu internet e intenta de nuevo.';
    }
  }

  @override
  Future<void> cerrarSesion() async {
    await supabase.auth.signOut();
    _usuarioActual = null;
    alCambiar?.call();
  }

  @override
  Future<String?> cambiarContrasena({
    required String contrasenaActual,
    required String contrasenaNueva,
  }) async {
    final correo = _usuarioActual?.correo;
    if (correo == null) {
      return 'No se encontró tu sesión. Vuelve a iniciar sesión.';
    }

    try {
      // Vuelve a iniciar sesión con la contraseña actual para confirmar
      // que de verdad es la persona dueña de la cuenta.
      await supabase.auth.signInWithPassword(
        email: correo,
        password: contrasenaActual,
      );
    } on AuthException catch (_) {
      return 'Tu contraseña actual no es correcta.';
    } catch (_) {
      return 'No se pudo conectar. Revisa tu internet e intenta de nuevo.';
    }

    try {
      await supabase.auth.updateUser(
        UserAttributes(password: contrasenaNueva),
      );
      return null;
    } on AuthException catch (e) {
      return _mensajeDeErrorLogin(e.message);
    } catch (_) {
      return 'No se pudo cambiar tu contraseña. Intenta de nuevo.';
    }
  }

  @override
  List<Usuario> obtenerUsuarios() => List.unmodifiable(_usuarios);

  @override
  Future<void> cargarUsuarios() async {
    final filas = await supabase
        .from('perfiles')
        .select()
        .order('fecha_registro');

    _usuarios = filas.map((f) => Usuario.desdeFila(f)).toList();
    alCambiar?.call();
  }

  @override
  bool actualizarUsuario(Usuario usuario) {
    final correoOcupado = _usuarios.any(
      (u) => u.id != usuario.id &&
          u.correo.trim().toLowerCase() == usuario.correo.trim().toLowerCase(),
    );

    if (correoOcupado) {
      return false;
    }

    final indice = _usuarios.indexWhere((u) => u.id == usuario.id);
    if (indice != -1) {
      _usuarios[indice] = usuario;
    }

    if (_usuarioActual?.id == usuario.id) {
      _usuarioActual = usuario;
    }

    alCambiar?.call();

    // Sincroniza en segundo plano; si falla, la próxima recarga
    // (cargarUsuarios) trae de vuelta el valor real de la base de datos.
    supabase.from('perfiles').update({
      'nombre': usuario.nombre,
      'apellidos': usuario.apellidos,
      'telefono': usuario.telefono,
      'rol': usuario.rol.name,
      'activo': usuario.activo,
    }).eq('id', usuario.id).catchError((_) {
      return <Map<String, dynamic>>[];
    });

    return true;
  }

  @override
  void cambiarEstadoActivo(String id, bool activo) {
    final indice = _usuarios.indexWhere((u) => u.id == id);
    if (indice != -1) {
      _usuarios[indice] = _usuarios[indice].copyWith(activo: activo);
    }

    if (_usuarioActual?.id == id) {
      _usuarioActual = _usuarioActual!.copyWith(activo: activo);
    }

    alCambiar?.call();

    supabase
        .from('perfiles')
        .update({'activo': activo})
        .eq('id', id)
        .catchError((_) => <Map<String, dynamic>>[]);
  }
}
