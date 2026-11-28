import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_client.dart';

/// Envía notificaciones reales a la bandeja de notificaciones del
/// dispositivo (Android/iOS), y las conecta con Supabase Realtime para
/// que aparezcan tan pronto se crea una fila nueva en la tabla
/// "notificaciones" dirigida al correo de la persona que tiene la app
/// abierta (en primer o segundo plano).
///
/// Nota importante: esto funciona mientras la app sigue viva (abierta o
/// minimizada). Para que lleguen notificaciones con la app totalmente
/// cerrada hace falta un servicio de "push" real (Firebase Cloud
/// Messaging), que es un proyecto aparte.
class NotificacionesLocales {
  NotificacionesLocales._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _inicializado = false;
  static RealtimeChannel? _canal;

  /// Debe llamarse una sola vez, al arrancar la app (en main()).
  static Future<void> inicializar() async {
    if (_inicializado) return;

    const inicioAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const inicioIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      const InitializationSettings(
        android: inicioAndroid,
        iOS: inicioIOS,
      ),
    );

    // Pide el permiso explícito de notificaciones en Android 13+.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    _inicializado = true;
  }

  static Future<void> _mostrar({
    required String titulo,
    required String mensaje,
  }) async {
    const detalles = NotificationDetails(
      android: AndroidNotificationDetails(
        'inprint_notificaciones',
        'Notificaciones de InPrint',
        channelDescription:
            'Avisos de pedidos, cotizaciones y cambios de estado.',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      titulo,
      mensaje,
      detalles,
    );
  }

  /// Empieza a escuchar notificaciones nuevas para [correo]. Llamar al
  /// iniciar sesión (o al entrar al dashboard). Cambia de usuaria/o:
  /// llama [detener] antes de volver a llamar esto con otro correo.
  static void escucharParaCorreo(String correo) {
    final correoLimpio = correo.trim().toLowerCase();
    if (correoLimpio.isEmpty) return;

    detener();

    _canal = supabase
        .channel('notificaciones-$correoLimpio')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notificaciones',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'correo_destinatario',
            value: correoLimpio,
          ),
          callback: (payload) {
            final fila = payload.newRecord;
            final titulo = fila['titulo'] as String? ?? 'InPrint';
            final mensaje = fila['mensaje'] as String? ?? '';
            _mostrar(titulo: titulo, mensaje: mensaje);
          },
        )
        .subscribe();
  }

  static void detener() {
    final canal = _canal;
    if (canal != null) {
      supabase.removeChannel(canal);
      _canal = null;
    }
  }
}
