import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/cotizacion.dart';
import '../../domain/repositories/cotizacion_repository.dart';

class CotizacionRepositoryImpl implements CotizacionRepository {
  @override
  VoidCallback? alCambiar;

  List<Cotizacion> _cotizaciones = [];
  RealtimeChannel? _canalRealtime;

  @override
  List<Cotizacion> obtenerCotizaciones() => List.unmodifiable(_cotizaciones);

  @override
  Future<void> cargarCotizaciones() async {
    final filas = await supabase.from('cotizaciones').select().order('fecha');
    _cotizaciones = filas.map((f) => Cotizacion.desdeFila(f)).toList();
    alCambiar?.call();
    _iniciarEscuchaEnVivoSiNecesario();
  }

  /// Igual que en pedidos: escucha cambios de la tabla "cotizaciones" y
  /// recarga sola, para que el cliente vea el estado actualizado (p. ej.
  /// cuando el admin manda una cotización nueva) sin esperar a navegar
  /// de nuevo a la pantalla.
  void _iniciarEscuchaEnVivoSiNecesario() {
    if (_canalRealtime != null) return;

    _canalRealtime = supabase
        .channel('cotizaciones-en-vivo')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'cotizaciones',
          callback: (_) => cargarCotizaciones(),
        )
        .subscribe();
  }

  @override
  List<Cotizacion> obtenerPorPedido(int pedidoId) {
    return _cotizaciones.where((c) => c.pedidoId == pedidoId).toList()
      ..sort((a, b) => b.version.compareTo(a.version));
  }

  @override
  Cotizacion? obtenerUltimaPorPedido(int pedidoId) {
    final lista = obtenerPorPedido(pedidoId);
    return lista.isEmpty ? null : lista.first;
  }

  @override
  Future<Cotizacion> crearCotizacion({
    required int pedidoId,
    required double precioEstimado,
    required String observaciones,
  }) async {
    final version = obtenerPorPedido(pedidoId).length + 1;

    final fila = await supabase
        .from('cotizaciones')
        .insert({
          'pedido_id': pedidoId,
          'precio_estimado': precioEstimado,
          'observaciones': observaciones,
          'version': version,
        })
        .select()
        .single();

    final cotizacion = Cotizacion.desdeFila(fila);
    _cotizaciones.add(cotizacion);
    alCambiar?.call();
    return cotizacion;
  }

  @override
  void responder(int cotizacionId, EstadoCotizacion respuesta) {
    final indice = _cotizaciones.indexWhere((c) => c.id == cotizacionId);
    if (indice != -1) {
      _cotizaciones[indice] = _cotizaciones[indice].copyWith(estado: respuesta);
    }
    alCambiar?.call();

    supabase
        .from('cotizaciones')
        .update({'estado': respuesta.name})
        .eq('id', cotizacionId)
        .catchError((_) => <Map<String, dynamic>>[]);
  }
}
