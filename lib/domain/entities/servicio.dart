class Servicio {
  final int id;
  final String nombre;
  final String descripcion;
  final String unidad;
  final bool activo;

  const Servicio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.unidad,
    this.activo = true,
  });

  Servicio copyWith({
    String? nombre,
    String? descripcion,
    String? unidad,
    bool? activo,
  }) {
    return Servicio(
      id: id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      unidad: unidad ?? this.unidad,
      activo: activo ?? this.activo,
    );
  }

  factory Servicio.desdeFila(Map<String, dynamic> fila) {
    return Servicio(
      id: (fila['id'] as num).toInt(),
      nombre: fila['nombre'] as String? ?? '',
      descripcion: fila['descripcion'] as String? ?? '',
      unidad: fila['unidad'] as String? ?? '',
      activo: fila['activo'] as bool? ?? true,
    );
  }
}
