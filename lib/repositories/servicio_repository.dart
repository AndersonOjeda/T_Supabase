import '../models/servicio.dart';
import '../services/supabase_service.dart';

class ServicioRepository {
  static const String _tabla = 'servicios';

  // Obtener todos los servicios activos
  static Future<List<Servicio>> obtenerTodos() async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select()
          .eq('activo', true)
          .order('nombre');
      
      return (response as List)
          .map((json) => Servicio.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener servicios: $e');
      return [];
    }
  }

  // Obtener servicio por ID
  static Future<Servicio?> obtenerPorId(String id) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select()
          .eq('id', id)
          .single();
      
      return Servicio.fromJson(response);
    } catch (e) {
      print('Error al obtener servicio: $e');
      return null;
    }
  }

  // Buscar servicios por nombre
  static Future<List<Servicio>> buscarPorNombre(String nombre) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select()
          .eq('activo', true)
          .ilike('nombre', '%$nombre%')
          .order('nombre');
      
      return (response as List)
          .map((json) => Servicio.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al buscar servicios: $e');
      return [];
    }
  }

  // Obtener servicios por rango de precio
  static Future<List<Servicio>> obtenerPorRangoPrecio({
    double? precioMinimo,
    double? precioMaximo,
  }) async {
    try {
      var query = SupabaseService.client
          .from(_tabla)
          .select()
          .eq('activo', true);

      if (precioMinimo != null) {
        query = query.gte('precio', precioMinimo);
      }
      
      if (precioMaximo != null) {
        query = query.lte('precio', precioMaximo);
      }

      final response = await query.order('precio');
      
      return (response as List)
          .map((json) => Servicio.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener servicios por precio: $e');
      return [];
    }
  }

  // Obtener servicios por duración
  static Future<List<Servicio>> obtenerPorDuracion({
    int? duracionMinima,
    int? duracionMaxima,
  }) async {
    try {
      var query = SupabaseService.client
          .from(_tabla)
          .select()
          .eq('activo', true);

      if (duracionMinima != null) {
        query = query.gte('duracion_minutos', duracionMinima);
      }
      
      if (duracionMaxima != null) {
        query = query.lte('duracion_minutos', duracionMaxima);
      }

      final response = await query.order('duracion_minutos');
      
      return (response as List)
          .map((json) => Servicio.fromJson(json))
          .toList();
    } catch (e) {
      print('Error al obtener servicios por duración: $e');
      return [];
    }
  }
}