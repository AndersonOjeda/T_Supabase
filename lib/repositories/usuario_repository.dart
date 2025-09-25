import '../models/usuario.dart';
import '../services/supabase_service.dart';

class UsuarioRepository {
  static const String _tabla = 'usuarios';

  // Obtener usuario por ID
  static Future<Usuario?> obtenerPorId(String id) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .select()
          .eq('id', id)
          .single();
      
      return Usuario.fromJson(response);
    } catch (e) {
      print('Error al obtener usuario: $e');
      return null;
    }
  }

  // Obtener usuario actual
  static Future<Usuario?> obtenerUsuarioActual() async {
    final user = SupabaseService.currentUser;
    if (user == null) return null;
    
    return await obtenerPorId(user.id);
  }

  // Crear usuario
  static Future<Usuario?> crear(Usuario usuario) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .insert(usuario.toJson())
          .select()
          .single();
      
      return Usuario.fromJson(response);
    } catch (e) {
      print('Error al crear usuario: $e');
      return null;
    }
  }

  // Actualizar usuario
  static Future<Usuario?> actualizar(String id, Map<String, dynamic> datos) async {
    try {
      final response = await SupabaseService.client
          .from(_tabla)
          .update(datos)
          .eq('id', id)
          .select()
          .single();
      
      return Usuario.fromJson(response);
    } catch (e) {
      print('Error al actualizar usuario: $e');
      return null;
    }
  }

  // Actualizar perfil del usuario actual
  static Future<Usuario?> actualizarPerfil({
    String? nombre,
    String? telefono,
    String? avatar,
  }) async {
    final user = SupabaseService.currentUser;
    if (user == null) return null;

    final datos = <String, dynamic>{};
    if (nombre != null) datos['nombre'] = nombre;
    if (telefono != null) datos['telefono'] = telefono;
    if (avatar != null) datos['avatar'] = avatar;

    return await actualizar(user.id, datos);
  }

  // Eliminar usuario
  static Future<bool> eliminar(String id) async {
    try {
      await SupabaseService.client
          .from(_tabla)
          .delete()
          .eq('id', id);
      
      return true;
    } catch (e) {
      print('Error al eliminar usuario: $e');
      return false;
    }
  }
}