import '../models/cita.dart';
import '../models/servicio.dart';
import '../models/usuario.dart';
import '../services/supabase_service.dart';

class CitaRepository {
  static const String _tabla = 'citas';

  // Obtener todas las citas del usuario actual
  static Future<List<Cita>> obtenerCitasUsuario() async {
    final user = SupabaseService.currentUser;
    if (user == null) return [];

    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .eq('usuario_id', user.id)
          .order('fecha_hora', ascending: false);
      
      return (response as List)
          .map((json) => Cita.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener citas del usuario: $e');
      return [];
    }
  }

  // Obtener citas futuras del usuario
  static Future<List<Cita>> obtenerCitasFuturas() async {
    final user = SupabaseService.currentUser;
    if (user == null) return [];

    try {
      final ahora = DateTime.now().toIso8601String();
      final response = await SupabaseService.client
          .from(_tabla)
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .eq('usuario_id', user.id)
          .gte('fecha_hora', ahora)
          .order('fecha_hora');
      
      return (response as List)
          .map((json) => Cita.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener citas futuras: $e');
      return [];
    }
  }

  // Obtener cita por ID
  static Future<Cita?> obtenerPorId(String id) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .eq('id', id)
          .single();
      
      return Cita.fromJson(response);
    } catch (e) {
      print('Error al obtener cita: $e');
      return null;
    }
  }

  // Crear nueva cita
  static Future<Cita?> crear({
    required String servicioId,
    required DateTime fechaHora,
    String? notas,
  }) async {
    final user = SupabaseService.currentUser;
    if (user == null) return null;

    try {
      // Verificar que no haya conflicto de horario
      final conflicto = await verificarConflictoHorario(fechaHora, servicioId);
      if (conflicto) {
        throw Exception('Ya existe una cita en ese horario');
      }

      final cita = Cita(
        id: '', // Se generará automáticamente
        usuarioId: user.id,
        servicioId: servicioId,
        fechaHora: fechaHora,
        estado: EstadoCita.pendiente,
        notas: notas,
        fechaCreacion: DateTime.now(),
      );

      final response = await SupabaseService.client
          .from(_tabla)
          .insert(cita.toJson())
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .single();
      
      return Cita.fromJson(response);
    } catch (e) {
      print('Error al crear cita: $e');
      return null;
    }
  }

  // Actualizar estado de cita
  static Future<Cita?> actualizarEstado(String id, EstadoCita nuevoEstado) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .update({'estado': nuevoEstado.name})
          .eq('id', id)
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .single();
      
      return Cita.fromJson(response);
    } catch (e) {
      print('Error al actualizar estado de cita: $e');
      return null;
    }
  }

  // Cancelar cita
  static Future<bool> cancelar(String id) async {
    try {
      final cita = await actualizarEstado(id, EstadoCita.cancelada);
      return cita != null;
    } catch (e) {
      print('Error al cancelar cita: $e');
      return false;
    }
  }

  // Reprogramar cita
  static Future<Cita?> reprogramar(String id, DateTime nuevaFechaHora) async {
    try {
      // Obtener la cita actual para verificar el servicio
      final citaActual = await obtenerPorId(id);
      if (citaActual == null) return null;

      // Verificar conflicto de horario
      final conflicto = await verificarConflictoHorario(
        nuevaFechaHora, 
        citaActual.servicioId,
        excludeCitaId: id,
      );
      if (conflicto) {
        throw Exception('Ya existe una cita en ese horario');
      }

      final response = await SupabaseService.client
          .from(_tabla)
          .update({'fecha_hora': nuevaFechaHora.toIso8601String()})
          .eq('id', id)
          .select('''
            *,
            servicio:servicios(*),
            usuario:usuarios(*)
          ''')
          .single();
      
      return Cita.fromJson(response);
    } catch (e) {
      print('Error al reprogramar cita: $e');
      return null;
    }
  }

  // Verificar conflicto de horario
  static Future<bool> verificarConflictoHorario(
    DateTime fechaHora, 
    String servicioId, {
    String? excludeCitaId,
  }) async {
    try {
      // Obtener duración del servicio
      final servicio = await SupabaseService.client
          .from('servicios')
          .select('duracion_minutos')
          .eq('id', servicioId)
          .single();
      
      final duracionMinutos = servicio['duracion_minutos'] as int;
      final finCita = fechaHora.add(Duration(minutes: duracionMinutos));

      var query = SupabaseService.client
          .from(_tabla)
          .select('id, fecha_hora, servicio_id')
          .neq('estado', 'cancelada')
          .or('fecha_hora.lte.${finCita.toIso8601String()},fecha_hora.gte.${fechaHora.toIso8601String()}');

      if (excludeCitaId != null) {
        query = query.neq('id', excludeCitaId);
      }

      final response = await query;
      
      // Verificar solapamiento más detallado
      for (final citaJson in response as List) {
        final citaFecha = DateTime.parse(citaJson['fecha_hora']);
        final citaServicioId = citaJson['servicio_id'];
        
        // Obtener duración de la cita existente
        final citaServicio = await SupabaseService.client
            .from('servicios')
            .select('duracion_minutos')
            .eq('id', citaServicioId)
            .single();
        
        final citaDuracion = citaServicio['duracion_minutos'] as int;
        final citaFin = citaFecha.add(Duration(minutes: citaDuracion));
        
        // Verificar solapamiento
        if ((fechaHora.isBefore(citaFin) && finCita.isAfter(citaFecha))) {
          return true; // Hay conflicto
        }
      }
      
      return false; // No hay conflicto
    } catch (e) {
      print('Error al verificar conflicto de horario: $e');
      return true; // En caso de error, asumir conflicto por seguridad
    }
  }

  // Obtener horarios disponibles para un día específico
  static Future<List<DateTime>> obtenerHorariosDisponibles(
    DateTime fecha,
    String servicioId,
  ) async {
    try {
      final horariosDisponibles = <DateTime>[];
      final inicioJornada = DateTime(fecha.year, fecha.month, fecha.day, 9, 0); // 9:00 AM
      final finJornada = DateTime(fecha.year, fecha.month, fecha.day, 18, 0); // 6:00 PM
      
      // Generar slots de 30 minutos
      DateTime horaActual = inicioJornada;
      while (horaActual.isBefore(finJornada)) {
        final conflicto = await verificarConflictoHorario(horaActual, servicioId);
        if (!conflicto && horaActual.isAfter(DateTime.now())) {
          horariosDisponibles.add(horaActual);
        }
        horaActual = horaActual.add(const Duration(minutes: 30));
      }
      
      return horariosDisponibles;
    } catch (e) {
      print('Error al obtener horarios disponibles: $e');
      return [];
    }
  }
}