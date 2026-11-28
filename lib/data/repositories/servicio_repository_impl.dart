import 'package:flutter/foundation.dart';

import '../../core/config/supabase_client.dart';
import '../../domain/entities/servicio.dart';
import '../../domain/repositories/servicio_repository.dart';

class ServicioRepositoryImpl implements ServicioRepository {
  @override
  VoidCallback? alCambiar;

  List<Servicio> _servicios = [];

  @override
  List<Servicio> obtenerServicios() => List.unmodifiable(_servicios);

  @override
  Future<void> cargarServicios() async {
    final filas = await supabase.from('servicios').select().order('id');
    _servicios = filas.map((f) => Servicio.desdeFila(f)).toList();
    alCambiar?.call();
  }

  @override
  Servicio agregarServicio({
    required String nombre,
    required String descripcion,
    required String unidad,
  }) {
    // Id temporal mientras se confirma el alta en Supabase; se
    // reemplaza por el id real en cuanto responde el servidor.
    final temporal = Servicio(
      id: -DateTime.now().microsecondsSinceEpoch,
      nombre: nombre.trim(),
      descripcion: descripcion.trim(),
      unidad: unidad.trim(),
    );

    _servicios.add(temporal);
    alCambiar?.call();

    supabase
        .from('servicios')
        .insert({
          'nombre': temporal.nombre,
          'descripcion': temporal.descripcion,
          'unidad': temporal.unidad,
        })
        .select()
        .single()
        .then((fila) {
          final indice = _servicios.indexWhere((s) => s.id == temporal.id);
          if (indice != -1) {
            _servicios[indice] = Servicio.desdeFila(fila);
            alCambiar?.call();
          }
        })
        .catchError((_) {
          _servicios.removeWhere((s) => s.id == temporal.id);
          alCambiar?.call();
          return null;
        });

    return temporal;
  }

  @override
  void editarServicio(Servicio servicio) {
    final indice = _servicios.indexWhere((s) => s.id == servicio.id);
    if (indice != -1) {
      _servicios[indice] = servicio;
    }
    alCambiar?.call();

    supabase.from('servicios').update({
      'nombre': servicio.nombre,
      'descripcion': servicio.descripcion,
      'unidad': servicio.unidad,
      'activo': servicio.activo,
    }).eq('id', servicio.id).catchError((_) => <Map<String, dynamic>>[]);
  }

  @override
  void cambiarEstadoActivo(int id, bool activo) {
    final indice = _servicios.indexWhere((s) => s.id == id);
    if (indice != -1) {
      _servicios[indice] = _servicios[indice].copyWith(activo: activo);
    }
    alCambiar?.call();

    supabase
        .from('servicios')
        .update({'activo': activo})
        .eq('id', id)
        .catchError((_) => <Map<String, dynamic>>[]);
  }
}
