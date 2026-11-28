import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_client.dart';

/// Recuperación de acceso con código de un solo uso (OTP):
///
/// 1. [solicitarCodigo] le pide a Supabase que mande un correo con un
///    código de 6 dígitos (se configura en "Authentication → Email
///    Templates → Reset Password" usando la variable {{ .Token }}).
/// 2. [confirmarCodigoYCambiarContrasena] verifica ese código y, si es
///    válido, establece la nueva contraseña.
///
/// Este flujo funciona igual en web, Android o iOS (incluido un .apk
/// instalado en cualquier celular), porque no depende de abrir un link
/// que regrese a la app: el código se escribe a mano dentro de la app.
class RecuperacionViewModel extends ChangeNotifier {
  bool enviando = false;
  String? error;
  String? mensajeExito;

  /// Correo para el que se pidió el código; lo guardamos para el
  /// segundo paso (verificar código) sin que la usuaria tenga que
  /// volver a escribirlo.
  String? correoEnProceso;

  /// true una vez que el código se mandó, para que la pantalla muestre
  /// el segundo paso (código + nueva contraseña).
  bool codigoEnviado = false;

  bool _esCorreoValido(String correo) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo);
  }

  Future<void> solicitarCodigo(String correo) async {
    error = null;
    mensajeExito = null;

    final correoLimpio = correo.trim();

    if (!_esCorreoValido(correoLimpio)) {
      error = 'Ingresa un correo válido.';
      notifyListeners();
      return;
    }

    enviando = true;
    notifyListeners();

    try {
      await supabase.auth.resetPasswordForEmail(correoLimpio);
    } catch (_) {
      // Por seguridad no revelamos si el correo existe o no: se
      // muestra el mismo mensaje de éxito en cualquier caso.
    }

    correoEnProceso = correoLimpio;
    codigoEnviado = true;
    enviando = false;
    mensajeExito = 'Si el correo está registrado, te enviamos un código '
        'de 6 dígitos. Revisa tu bandeja de entrada (y spam).';

    notifyListeners();
  }

  /// Vuelve al paso 1 (por si la usuaria se equivocó de correo o el
  /// código expiró y quiere pedir uno nuevo).
  void reiniciar() {
    codigoEnviado = false;
    correoEnProceso = null;
    error = null;
    mensajeExito = null;
    notifyListeners();
  }

  Future<bool> confirmarCodigoYCambiarContrasena({
    required String codigo,
    required String nuevaContrasena,
    required String confirmarContrasena,
  }) async {
    error = null;

    final correo = correoEnProceso;
    final codigoLimpio = codigo.trim();

    if (correo == null) {
      error = 'Vuelve a pedir el código.';
      notifyListeners();
      return false;
    }
    if (codigoLimpio.isEmpty) {
      error = 'Ingresa el código que te llegó por correo.';
      notifyListeners();
      return false;
    }
    if (nuevaContrasena.length < 6) {
      error = 'La contraseña debe tener al menos 6 caracteres.';
      notifyListeners();
      return false;
    }
    if (nuevaContrasena != confirmarContrasena) {
      error = 'Las contraseñas no coinciden.';
      notifyListeners();
      return false;
    }

    enviando = true;
    notifyListeners();

    try {
      await supabase.auth.verifyOTP(
        type: OtpType.recovery,
        email: correo,
        token: codigoLimpio,
      );

      await supabase.auth.updateUser(
        UserAttributes(password: nuevaContrasena),
      );

      // No dejamos sesión iniciada: que vuelva a entrar con su
      // contraseña nueva desde la pantalla de login.
      await supabase.auth.signOut();

      enviando = false;
      mensajeExito = null;
      codigoEnviado = false;
      correoEnProceso = null;
      notifyListeners();
      return true;
    } on AuthException catch (e) {
      enviando = false;
      error = _mensajeDeError(e.message);
      notifyListeners();
      return false;
    } catch (_) {
      enviando = false;
      error = 'No se pudo completar el cambio. Intenta de nuevo.';
      notifyListeners();
      return false;
    }
  }

  String _mensajeDeError(String mensajeOriginal) {
    final m = mensajeOriginal.toLowerCase();
    if (m.contains('token') || m.contains('otp') || m.contains('expired') || m.contains('invalid')) {
      return 'El código no es válido o ya expiró. Pide uno nuevo.';
    }
    return 'No se pudo verificar el código. Intenta de nuevo.';
  }
}
