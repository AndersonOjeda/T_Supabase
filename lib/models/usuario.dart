class Usuario {
  final String id;
  final String email;
  final String nombre;
  final String? telefono;
  final String? avatar;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;

  Usuario({
    required this.id,
    required this.email,
    required this.nombre,
    this.telefono,
    this.avatar,
    required this.fechaCreacion,
    this.fechaActualizacion,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as String,
      email: json['email'] as String,
      nombre: json['nombre'] as String,
      telefono: json['telefono'] as String?,
      avatar: json['avatar'] as String?,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaActualizacion: json['fecha_actualizacion'] != null
          ? DateTime.parse(json['fecha_actualizacion'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'nombre': nombre,
      'telefono': telefono,
      'avatar': avatar,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  Usuario copyWith({
    String? id,
    String? email,
    String? nombre,
    String? telefono,
    String? avatar,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
  }) {
    return Usuario(
      id: id ?? this.id,
      email: email ?? this.email,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      avatar: avatar ?? this.avatar,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
    );
  }
}