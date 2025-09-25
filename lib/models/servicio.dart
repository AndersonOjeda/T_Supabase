class Servicio {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final int duracionMinutos;
  final String? imagen;
  final bool activo;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;

  Servicio({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.duracionMinutos,
    this.imagen,
    this.activo = true,
    required this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory Servicio.fromJson(Map<String, dynamic> json) {
    return Servicio(
      id: json['id'] as String,
      nombre: json['nombre'] as String,
      descripcion: json['descripcion'] as String,
      precio: (json['precio'] as num).toDouble(),
      duracionMinutos: json['duracion_minutos'] as int,
      imagen: json['imagen'] as String?,
      activo: json['activo'] as bool? ?? true,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaActualizacion: json['fecha_actualizacion'] != null
          ? DateTime.parse(json['fecha_actualizacion'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'duracion_minutos': duracionMinutos,
      'imagen': imagen,
      'activo': activo,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  Servicio copyWith({
    String? id,
    String? nombre,
    String? descripcion,
    double? precio,
    int? duracionMinutos,
    String? imagen,
    bool? activo,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Servicio(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      duracionMinutos: duracionMinutos ?? this.duracionMinutos,
      imagen: imagen ?? this.imagen,
      activo: activo ?? this.activo,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }

  String get duracionFormateada {
    final horas = duracionMinutos ~/ 60;
    final minutos = duracionMinutos % 60;
    
    if (horas > 0 && minutos > 0) {
      return '${horas}h ${minutos}min';
    } else if (horas > 0) {
      return '${horas}h';
    } else {
      return '${minutos}min';
    }
  }
}