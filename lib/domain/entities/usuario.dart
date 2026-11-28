
enum RolUsuario {
  cliente,
  operador,
  administrador,
}

class Usuario {
  /// UUID que asigna Supabase Auth (antes era un entero local).
  final String id;
  final String nombre;
  final String apellidos;
  final String correo;
  final String telefono;

  final RolUsuario rol;
  final bool activo;
  final DateTime fechaRegistro;

  const Usuario({
    required this.id,
    required this.nombre,
    this.apellidos = '',
    required this.correo,
    this.telefono = '',
    required this.rol,
    this.activo = true,
    required this.fechaRegistro,
  });

  /// Nombre completo para mostrar en la interfaz.
  String get nombreCompleto =>
      apellidos.trim().isEmpty ? nombre : '$nombre $apellidos';

  factory Usuario.desdeFila(Map<String, dynamic> fila) {
    return Usuario(
      id: fila['id'] as String,
      nombre: fila['nombre'] as String? ?? '',
      apellidos: fila['apellidos'] as String? ?? '',
      correo: fila['correo'] as String? ?? '',
      telefono: fila['telefono'] as String? ?? '',
      rol: RolUsuario.values.firstWhere(
        (r) => r.name == fila['rol'],
        orElse: () => RolUsuario.cliente,
      ),
      activo: fila['activo'] as bool? ?? true,
      fechaRegistro: fila['fecha_registro'] != null
          ? DateTime.parse(fila['fecha_registro'] as String)
          : DateTime.now(),
    );
  }

  Usuario copyWith({
    String? nombre,
    String? apellidos,
    String? correo,
    String? telefono,
    RolUsuario? rol,
    bool? activo,
  }) {
    return Usuario(
      id: id,
      nombre: nombre ?? this.nombre,
      apellidos: apellidos ?? this.apellidos,
      correo: correo ?? this.correo,
      telefono: telefono ?? this.telefono,
      rol: rol ?? this.rol,
      activo: activo ?? this.activo,
      fechaRegistro: fechaRegistro,
    );
  }
}

String nombreRol(RolUsuario rol) {
  switch (rol) {
    case RolUsuario.cliente:
      return 'Cliente';
    case RolUsuario.operador:
      return 'Operador';
    case RolUsuario.administrador:
      return 'Administrador';
  }
}
