/// Tamaño máximo permitido por archivo adjunto: 10 MB.
///
/// Se valida tanto en la pantalla (antes de intentar subirlo, para dar
/// una respuesta inmediata) como sería ideal reforzarlo también del
/// lado del servidor (límite de tamaño del bucket en Supabase Storage).
const int tamanoMaximoArchivoBytes = 10 * 1024 * 1024;

class ArchivoAdjunto {
  final int id;
  final String nombre;
  final String tipo;
  final DateTime fechaCarga;

  /// URL pública del archivo ya subido a Supabase Storage.
  final String url;

  /// Tamaño real del archivo en bytes (para mostrarlo en la UI).
  final int tamanoBytes;

  const ArchivoAdjunto({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.fechaCarga,
    this.url = '',
    this.tamanoBytes = 0,
  });

  Map<String, dynamic> aJson() => {
        'id': id,
        'nombre': nombre,
        'tipo': tipo,
        'fechaCarga': fechaCarga.toIso8601String(),
        'url': url,
        'tamanoBytes': tamanoBytes,
      };

  factory ArchivoAdjunto.desdeJson(Map<String, dynamic> json) {
    return ArchivoAdjunto(
      id: (json['id'] as num).toInt(),
      nombre: json['nombre'] as String? ?? '',
      tipo: json['tipo'] as String? ?? '',
      fechaCarga: DateTime.parse(json['fechaCarga'] as String),
      url: json['url'] as String? ?? '',
      tamanoBytes: (json['tamanoBytes'] as num?)?.toInt() ?? 0,
    );
  }
}
