import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;
  
  // Métodos de autenticación
  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    Map<String, dynamic>? data,
  }) async {
    return await client.auth.signUp(
      email: email,
      password: password,
      data: data,
    );
  }
  
  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return await client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
  
  static Future<void> signOut() async {
    await client.auth.signOut();
  }
  
  // Reenviar email de confirmación
  static Future<void> resendConfirmation({
    required String email,
  }) async {
    await client.auth.resend(
      type: OtpType.signup,
      email: email,
    );
  }
  
  // Verificar código de email
  static Future<AuthResponse> verifyEmailCode({
    required String email,
    required String token,
  }) async {
    return await client.auth.verifyOTP(
      email: email,
      token: token,
      type: OtpType.signup,
    );
  }
  
  static User? get currentUser => client.auth.currentUser;
  
  static Stream<AuthState> get authStateChanges => client.auth.onAuthStateChange;
  
  // Métodos para servicios
  static Future<List<Map<String, dynamic>>> getServicios() async {
    final response = await client
        .from('servicios')
        .select('*')
        .eq('activo', true)
        .order('nombre');
    
    return List<Map<String, dynamic>>.from(response);
  }
  
  // Métodos para citas
  static Future<List<Map<String, dynamic>>> getCitasUsuario() async {
    final user = currentUser;
    if (user == null) throw Exception('Usuario no autenticado');
    
    final response = await client
        .from('citas')
        .select('''
          *,
          servicios (
            nombre,
            descripcion,
            precio,
            duracion_minutos
          )
        ''')
        .eq('usuario_id', user.id)
        .order('fecha_hora');
    
    return List<Map<String, dynamic>>.from(response);
  }
  
  static Future<Map<String, dynamic>> crearCita({
    required String servicioId,
    required DateTime fechaHora,
    String? notas,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('Usuario no autenticado');
    
    final response = await client
        .from('citas')
        .insert({
          'usuario_id': user.id,
          'servicio_id': servicioId,
          'fecha_hora': fechaHora.toIso8601String(),
          'notas': notas,
        })
        .select()
        .single();
    
    return response;
  }
  
  // Método para obtener información del usuario actual
  static Future<Map<String, dynamic>?> getUsuarioActual() async {
    final user = currentUser;
    if (user == null) return null;
    
    final response = await client
        .from('usuarios')
        .select('*')
        .eq('id', user.id)
        .maybeSingle();
    
    return response;
  }
  
  // Método para verificar la conexión con datos de prueba
  static Future<Map<String, dynamic>> verificarConexion() async {
    try {
      // Obtener servicios disponibles
      final servicios = await getServicios();
      
      // Si no hay servicios, crear servicios de ejemplo para peluquería
      if (servicios.isEmpty) {
        await _crearServiciosEjemplo();
        final nuevosServicios = await getServicios();
        
        // Obtener información del usuario si está autenticado
        final usuario = await getUsuarioActual();
        
        // Obtener citas del usuario si está autenticado
        List<Map<String, dynamic>> citas = [];
        if (usuario != null) {
          citas = await getCitasUsuario();
        }
        
        return {
          'conexion_exitosa': true,
          'servicios_disponibles': nuevosServicios.length,
          'servicios': nuevosServicios,
          'usuario_autenticado': usuario != null,
          'usuario': usuario,
          'citas_usuario': citas.length,
          'citas': citas,
          'servicios_creados': true,
          'timestamp': DateTime.now().toIso8601String(),
        };
      }
      
      // Obtener información del usuario si está autenticado
      final usuario = await getUsuarioActual();
      
      // Obtener citas del usuario si está autenticado
      List<Map<String, dynamic>> citas = [];
      if (usuario != null) {
        citas = await getCitasUsuario();
      }
      
      return {
        'conexion_exitosa': true,
        'servicios_disponibles': servicios.length,
        'servicios': servicios,
        'usuario_autenticado': usuario != null,
        'usuario': usuario,
        'citas_usuario': citas.length,
        'citas': citas,
        'timestamp': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      return {
        'conexion_exitosa': false,
        'error': e.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };
    }
  }

  static Future<void> _crearServiciosEjemplo() async {
    final serviciosEjemplo = [
      {
        'nombre': 'Corte de Cabello Clásico',
        'descripcion': 'Corte tradicional con tijeras, incluye lavado y secado',
        'precio': 25000,
        'duracion_minutos': 45,
        'categoria': 'Cortes',
        'activo': true,
      },
      {
        'nombre': 'Corte y Barba',
        'descripcion': 'Corte de cabello + arreglo de barba con navaja',
        'precio': 35000,
        'duracion_minutos': 60,
        'categoria': 'Cortes',
        'activo': true,
      },
      {
        'nombre': 'Coloración Completa',
        'descripcion': 'Tinte completo con productos profesionales',
        'precio': 80000,
        'duracion_minutos': 120,
        'categoria': 'Coloración',
        'activo': true,
      },
      {
        'nombre': 'Mechas y Reflejos',
        'descripcion': 'Mechas californianas o reflejos naturales',
        'precio': 65000,
        'duracion_minutos': 90,
        'categoria': 'Coloración',
        'activo': true,
      },
      {
        'nombre': 'Tratamiento Capilar',
        'descripcion': 'Hidratación profunda con mascarilla nutritiva',
        'precio': 40000,
        'duracion_minutos': 60,
        'categoria': 'Tratamientos',
        'activo': true,
      },
      {
        'nombre': 'Peinado para Eventos',
        'descripcion': 'Peinado elegante para ocasiones especiales',
        'precio': 50000,
        'duracion_minutos': 75,
        'categoria': 'Peinados',
        'activo': true,
      },
      {
        'nombre': 'Manicure Completa',
        'descripcion': 'Cuidado completo de uñas con esmaltado',
        'precio': 20000,
        'duracion_minutos': 45,
        'categoria': 'Manicure',
        'activo': true,
      },
      {
        'nombre': 'Depilación de Cejas',
        'descripcion': 'Diseño y depilación profesional de cejas',
        'precio': 15000,
        'duracion_minutos': 30,
        'categoria': 'Cejas',
        'activo': true,
      },
      {
        'nombre': 'Alisado Brasileño',
        'descripcion': 'Tratamiento alisador con queratina',
        'precio': 120000,
        'duracion_minutos': 180,
        'categoria': 'Tratamientos',
        'activo': true,
      },
      {
        'nombre': 'Corte Infantil',
        'descripcion': 'Corte especial para niños con ambiente divertido',
        'precio': 18000,
        'duracion_minutos': 30,
        'categoria': 'Cortes',
        'activo': true,
      },
    ];

    for (final servicio in serviciosEjemplo) {
      try {
        await client.from('servicios').insert(servicio);
      } catch (e) {
        print('Error creando servicio ${servicio['nombre']}: $e');
      }
    }
  }
}