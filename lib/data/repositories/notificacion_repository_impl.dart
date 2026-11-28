import 'package:flutter/foundation.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/notificacion.dart';
import '../../domain/repositories/notificacion_repository.dart';

class NotificacionRepositoryImpl implements NotificacionRepository {
  @override
  VoidCallback? alCambiar;

  List<Notificacion> _notificaciones = [];

  @override
  List<Notificacion> obtenerPara(String correo) {
    final correoLimpio = correo.trim().toLowerCase();

    return _notificaciones
        .where((n) => n.correoDestinatario.toLowerCase() == correoLimpio)
        .toList()
      ..sort((a, b) => b.fecha.compareTo(a.fecha));
  }

  @override
  Future<void> cargarNotificaciones() async {
    final filas =
        await supabase.from('notificaciones').select().order('fecha');
    _notificaciones = filas.map((f) => Notificacion.desdeFila(f)).toList();
    alCambiar?.call();
  }

  @override
  int contarNoLeidas(String correo) {
    return obtenerPara(correo).where((n) => !n.leida).length;
  }

  @override
  void marcarLeida(int id) {
    final indice = _notificaciones.indexWhere((n) => n.id == id);

    if (indice != -1) {
      _notificaciones[indice] = _notificaciones[indice].marcarLeida();
    }
    alCambiar?.call();

    supabase
        .from('notificaciones')
        .update({'leida': true})
        .eq('id', id)
        .catchError((_) => <Map<String, dynamic>>[]);
  }

  @override
  Notificacion crear({
    required String correoDestinatario,
    required String titulo,
    required String mensaje,
    int? pedidoId,
  }) {
    final temporal = Notificacion(
      id: -DateTime.now().microsecondsSinceEpoch,
      correoDestinatario: correoDestinatario.trim().toLowerCase(),
      titulo: titulo,
      mensaje: mensaje,
      fecha: DateTime.now(),
      pedidoId: pedidoId,
    );

    _notificaciones.add(temporal);
    alCambiar?.call();

    supabase
        .from('notificaciones')
        .insert({
          'correo_destinatario': temporal.correoDestinatario,
          'titulo': titulo,
          'mensaje': mensaje,
          'pedido_id': pedidoId,
        })
        .select()
        .single()
        .then((fila) {
          final indice =
              _notificaciones.indexWhere((n) => n.id == temporal.id);
          if (indice != -1) {
            _notificaciones[indice] = Notificacion.desdeFila(fila);
            alCambiar?.call();
          }
        })
        .catchError((_) {
          _notificaciones.removeWhere((n) => n.id == temporal.id);
          alCambiar?.call();
          return null;
        });

    return temporal;
  }

  @override
  Future<void> notificarAdministracion({
    required String titulo,
    required String mensaje,
    int? pedidoId,
  }) async {
    try {
      // Esto se llama normalmente desde la sesión de un cliente (al crear
      // un pedido o responder una cotización), que por seguridad NO puede
      // leer los correos de otras cuentas directamente (ver política
      // "ver_perfiles" en supabase/esquema.sql). Por eso se usa esta
      // función de base de datos ("security definer"), que sí puede
      // leerlos y crea las notificaciones ella misma, saltándose ese
      // límite solo para este caso puntual.
      await supabase.rpc('notificar_administracion', params: {
        'p_titulo': titulo,
        'p_mensaje': mensaje,
        'p_pedido_id': pedidoId,
      });

      // Refresca la lista local para que, si quien hizo la acción
      // también es admin/operador, vea su propia notificación al toque.
      await cargarNotificaciones();
    } catch (_) {
      // Si falla (p. ej. sin conexión), simplemente no se notifica al
      // equipo; no debe tumbar la acción principal del usuario.
    }
  }
}
