import 'servicio.dart';
import 'usuario.dart';

enum EstadoCita {
  pendiente,
  confirmada,
  completada,
  cancelada,
}

class Cita {
  final String id;
  final String usuarioId;
  final String servicioId;
  final DateTime fechaHora;
  final EstadoCita estado;
  final String? notas;
  final DateTime fechaCreacion;
  final DateTime? fechaActualizacion;
  
  // Objetos relacionados (opcional, para cuando se cargan con joins)
  final Usuario? usuario;
  final Servicio? servicio;

  Cita({
    required this.id,
    required this.usuarioId,
    required this.servicioId,
    required this.fechaHora,
    required this.estado,
    this.notas,
    required this.fechaCreacion,
    this.fechaActualizacion,
    this.usuario,
    this.servicio,
  });

  factory Cita.fromJson(Map<String, dynamic> json) {
    return Cita(
      id: json['id'] as String,
      usuarioId: json['usuario_id'] as String,
      servicioId: json['servicio_id'] as String,
      fechaHora: DateTime.parse(json['fecha_hora'] as String),
      estado: EstadoCita.values.firstWhere(
        (e) => e.name == json['estado'],
        orElse: () => EstadoCita.pendiente,
      ),
      notas: json['notas'] as String?,
      fechaCreacion: DateTime.parse(json['fecha_creacion'] as String),
      fechaActualizacion: json['fecha_actualizacion'] != null
          ? DateTime.parse(json['fecha_actualizacion'] as String)
          : null,
      usuario: json['usuario'] != null 
          ? Usuario.fromJson(json['usuario'] as Map<String, dynamic>)
          : null,
      servicio: json['servicio'] != null 
          ? Servicio.fromJson(json['servicio'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'usuario_id': usuarioId,
      'servicio_id': servicioId,
      'fecha_hora': fechaHora.toIso8601String(),
      'estado': estado.name,
      'notas': notas,
      'fecha_creacion': fechaCreacion.toIso8601String(),
      'fecha_actualizacion': fechaActualizacion?.toIso8601String(),
    };
  }

  Cita copyWith({
    String? id,
    String? usuarioId,
    String? servicioId,
    DateTime? fechaHora,
    EstadoCita? estado,
    String? notas,
    DateTime? fechaCreacion,
    DateTime? fechaActualizacion,
    Usuario? usuario,
    Servicio? servicio,
  }) {
    return Cita(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      servicioId: servicioId ?? this.servicioId,
      fechaHora: fechaHora ?? this.fechaHora,
      estado: estado ?? this.estado,
      notas: notas ?? this.notas,
      fechaCreacion: fechaCreacion ?? this.fechaCreacion,
      fechaActualizacion: fechaActualizacion ?? this.fechaActualizacion,
      usuario: usuario ?? this.usuario,
      servicio: servicio ?? this.servicio,
    );
  }

  String get estadoTexto {
    switch (estado) {
      case EstadoCita.pendiente:
        return 'Pendiente';
      case EstadoCita.confirmada:
        return 'Confirmada';
      case EstadoCita.completada:
        return 'Completada';
      case EstadoCita.cancelada:
        return 'Cancelada';
    }
  }

  bool get puedeSerCancelada {
    return estado == EstadoCita.pendiente || estado == EstadoCita.confirmada;
  }

  bool get esFutura {
    return fechaHora.isAfter(DateTime.now());
  }
}