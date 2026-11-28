class DetallePedido {
  final String servicio;
  final int cantidad;
  final String tamano;
  final String material;
  final String acabado;
  final String especificaciones;

  /// Precio unitario definido como parte de la cotización aprobada.
  /// Mientras no exista cotización, se mantiene en 0.
  final double precioUnitario;

  const DetallePedido({
    required this.servicio,
    required this.cantidad,
    required this.tamano,
    required this.material,
    required this.acabado,
    this.especificaciones = '',
    this.precioUnitario = 0,
  });

  double get subtotal => precioUnitario * cantidad;

  DetallePedido copyWith({double? precioUnitario}) {
    return DetallePedido(
      servicio: servicio,
      cantidad: cantidad,
      tamano: tamano,
      material: material,
      acabado: acabado,
      especificaciones: especificaciones,
      precioUnitario: precioUnitario ?? this.precioUnitario,
    );
  }

  Map<String, dynamic> aJson() => {
        'servicio': servicio,
        'cantidad': cantidad,
        'tamano': tamano,
        'material': material,
        'acabado': acabado,
        'especificaciones': especificaciones,
        'precioUnitario': precioUnitario,
      };

  factory DetallePedido.desdeJson(Map<String, dynamic> json) {
    return DetallePedido(
      servicio: json['servicio'] as String? ?? '',
      cantidad: (json['cantidad'] as num?)?.toInt() ?? 1,
      tamano: json['tamano'] as String? ?? '',
      material: json['material'] as String? ?? '',
      acabado: json['acabado'] as String? ?? '',
      especificaciones: json['especificaciones'] as String? ?? '',
      precioUnitario: (json['precioUnitario'] as num?)?.toDouble() ?? 0,
    );
  }
}
