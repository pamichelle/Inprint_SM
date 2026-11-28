import 'package:flutter/material.dart';

import '../../domain/entities/servicio.dart';
import '../../domain/repositories/servicio_repository.dart';

class ServiciosViewModel extends ChangeNotifier {
  final ServicioRepository _servicioRepository;

  ServiciosViewModel(this._servicioRepository) {
    _servicioRepository.alCambiar = notifyListeners;
  }

  String? error;

  List<Servicio> get servicios => _servicioRepository.obtenerServicios();

  Future<void> cargarServicios() => _servicioRepository.cargarServicios();

  /// Servicios que el cliente puede seleccionar en un pedido nuevo (los
  /// inactivos no pueden elegirse).
  List<Servicio> get serviciosActivos =>
      servicios.where((s) => s.activo).toList();

  List<Servicio> buscar(String texto) {
    final textoLimpio = texto.trim().toLowerCase();

    if (textoLimpio.isEmpty) {
      return servicios;
    }

    return servicios
        .where((s) => s.nombre.toLowerCase().contains(textoLimpio))
        .toList();
  }

  bool guardarServicio({
    Servicio? existente,
    required String nombre,
    required String descripcion,
    required String unidad,
  }) {
    error = null;

    if (nombre.trim().isEmpty || unidad.trim().isEmpty) {
      error = 'Ingresa al menos el nombre y la unidad.';
      notifyListeners();
      return false;
    }

    if (existente == null) {
      _servicioRepository.agregarServicio(
        nombre: nombre,
        descripcion: descripcion,
        unidad: unidad,
      );
    } else {
      _servicioRepository.editarServicio(
        existente.copyWith(
          nombre: nombre.trim(),
          descripcion: descripcion.trim(),
          unidad: unidad.trim(),
        ),
      );
    }

    return true;
  }

  void cambiarEstadoActivo(int id, bool activo) {
    _servicioRepository.cambiarEstadoActivo(id, activo);
  }
}
