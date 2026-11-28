class Rol {
  final int id;

  /// Clave fija interna ("cliente", "operador", "administrador"). NO es
  /// editable: todo el sistema de permisos depende de que esta palabra
  /// nunca cambie.
  final String nombre;

  /// Nombre que se ve en la app (ej. "Administrador"). Este SÍ se puede
  /// editar desde la pantalla de Roles.
  final String etiqueta;

  final String descripcion;

  /// Los 3 roles base del sistema (cliente, operador, administrador) son
  /// fijos: no pueden eliminarse porque la navegación y los permisos de
  /// la app dependen de ellos. Solo puede editarse su etiqueta y su
  /// descripción.
  final bool fijo;

  const Rol({
    required this.id,
    required this.nombre,
    required this.etiqueta,
    required this.descripcion,
    this.fijo = false,
  });

  Rol copyWith({String? etiqueta, String? descripcion}) {
    return Rol(
      id: id,
      nombre: nombre,
      etiqueta: etiqueta ?? this.etiqueta,
      descripcion: descripcion ?? this.descripcion,
      fijo: fijo,
    );
  }

  factory Rol.desdeFila(Map<String, dynamic> fila) {
    final nombre = fila['nombre'] as String? ?? '';
    final etiqueta = fila['nombre_visible'] as String?;

    return Rol(
      id: (fila['id'] as num).toInt(),
      nombre: nombre,
      etiqueta: (etiqueta == null || etiqueta.trim().isEmpty)
          ? _conMayusculaInicial(nombre)
          : etiqueta,
      descripcion: fila['descripcion'] as String? ?? '',
      fijo: fila['fijo'] as bool? ?? true,
    );
  }
}

/// "administrador" -> "Administrador"
String _conMayusculaInicial(String texto) {
  if (texto.trim().isEmpty) return texto;
  return texto[0].toUpperCase() + texto.substring(1);
}
