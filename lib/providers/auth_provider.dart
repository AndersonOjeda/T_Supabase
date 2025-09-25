import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthState;
import 'package:gotrue/gotrue.dart' as gotrue;
import '../models/usuario.dart';
import '../services/supabase_service.dart';
import '../repositories/usuario_repository.dart';

// Estado de autenticación
class AuthState {
  final bool isLoading;
  final User? user;
  final Usuario? usuario;
  final String? error;

  AuthState({
    this.isLoading = true,
    this.user,
    this.usuario,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    User? user,
    Usuario? usuario,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      usuario: usuario ?? this.usuario,
      error: error ?? this.error,
    );
  }

  bool get isAuthenticated => user != null;
}

// Notificador de autenticación
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(isLoading: true)) {
    _init();
  }

  void _init() async {
    // Pequeño delay para asegurar que Supabase esté completamente inicializado
    await Future.delayed(const Duration(milliseconds: 100));
    
    try {
      // Escuchar cambios en el estado de autenticación
      SupabaseService.authStateChanges.listen((gotrue.AuthState authState) {
        print('🔄 AuthProvider: Cambio en estado de auth detectado');
        print('🔄 AuthProvider: Usuario en sesión: ${authState.session?.user != null}');
        _handleAuthStateChange(authState.session?.user);
      });

      // Verificar usuario actual al inicializar
      final currentUser = SupabaseService.currentUser;
      if (currentUser != null) {
        _handleAuthStateChange(currentUser);
      } else {
        // Si no hay usuario, marcar como no cargando
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      // Si hay error, marcar como no cargando
      state = state.copyWith(isLoading: false, error: 'Error de inicialización: $e');
    }
  }

  Future<void> _handleAuthStateChange(User? user) async {
    print('🔄 AuthProvider: _handleAuthStateChange llamado');
    print('🔄 AuthProvider: Usuario: ${user != null ? user.email : 'null'}');
    
    if (user != null) {
      print('🔄 AuthProvider: Usuario autenticado, cargando perfil...');
      // Usuario autenticado, cargar datos del perfil
      try {
        print('🔄 AuthProvider: Intentando cargar perfil para usuario ID: ${user.id}');
        final usuario = await UsuarioRepository.obtenerPorId(user.id);
        print('🔄 AuthProvider: Perfil cargado: ${usuario != null}');
        if (usuario != null) {
          print('🔄 AuthProvider: Datos del usuario: ${usuario.nombre}');
        } else {
          print('🔄 AuthProvider: No se encontró el perfil del usuario en la BD');
        }
        state = state.copyWith(
          user: user,
          usuario: usuario,
          isLoading: false,
          error: null,
        );
        print('🔄 AuthProvider: Estado actualizado - isLoading: false, isAuthenticated: true');
      } catch (e) {
        print('🔄 AuthProvider: Error al cargar perfil: $e');
        print('🔄 AuthProvider: Stack trace: ${StackTrace.current}');
        state = state.copyWith(
          user: user,
          usuario: null,
          isLoading: false,
          error: 'Error al cargar perfil: $e',
        );
      }
    } else {
      print('🔄 AuthProvider: Usuario no autenticado');
      // Usuario no autenticado - mantener isLoading en false
      state = state.copyWith(
        user: null,
        usuario: null,
        isLoading: false,
        error: null,
      );
      print('🔄 AuthProvider: Estado actualizado - isLoading: false, isAuthenticated: false');
    }
  }

  // Registro de usuario
  Future<bool> signUp({
    required String email,
    required String password,
    required String nombre,
    String? telefono,
  }) async {
    print('🔄 AuthProvider: Iniciando registro para $email');
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('🔄 AuthProvider: Llamando a SupabaseService.signUp');
      final response = await SupabaseService.signUp(
        email: email,
        password: password,
        data: {
          'nombre': nombre,
          'telefono': telefono,
        },
      );

      print('🔄 AuthProvider: Respuesta de signUp recibida');
      print('🔄 AuthProvider: Usuario creado: ${response.user != null}');
      
      if (response.user != null) {
        print('🔄 AuthProvider: Usuario registrado exitosamente');
        print('🔄 AuthProvider: ID del usuario: ${response.user!.id}');
        print('🔄 AuthProvider: Email del usuario: ${response.user!.email}');
        
        // El authStateChanges listener debería manejar automáticamente el cambio
        // Pero por si acaso, esperamos un poco y verificamos el estado actual
        await Future.delayed(const Duration(milliseconds: 2000));
        
        // Verificar si el listener ya actualizó el estado
        final currentUser = SupabaseService.currentUser;
        print('🔄 AuthProvider: Usuario actual después del delay: ${currentUser?.email}');
        
        if (currentUser != null && state.isLoading) {
          print('🔄 AuthProvider: El listener no actualizó el estado, forzando actualización...');
          await _handleAuthStateChange(currentUser);
        } else if (currentUser == null) {
          print('🔄 AuthProvider: Usuario es null después del registro, posiblemente necesita confirmación de email');
          print('🔄 AuthProvider: Actualizando estado a no cargando para permitir navegación');
          // Actualizar el estado para que no esté cargando
          state = state.copyWith(isLoading: false);
        }
        
        print('🔄 AuthProvider: Registro completado, retornando true');
        return true;
      } else {
        print('🔄 AuthProvider: Error - no se creó el usuario');
        state = state.copyWith(
          isLoading: false,
          error: 'Error al crear la cuenta',
        );
        return false;
      }
    } catch (e) {
      print('🔄 AuthProvider: Error en signUp: $e');
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  // Inicio de sesión
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    print('🔄 AuthProvider: Iniciando login para $email');
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('🔄 AuthProvider: Llamando a SupabaseService.signIn');
      final response = await SupabaseService.signIn(
        email: email,
        password: password,
      );

      print('🔄 AuthProvider: Respuesta de signIn recibida');
      print('🔄 AuthProvider: Usuario en respuesta: ${response.user != null}');
      print('🔄 AuthProvider: Session en respuesta: ${response.session != null}');

      if (response.user != null) {
        print('🔄 AuthProvider: Login exitoso para ${response.user!.email}');
        print('🔄 AuthProvider: Email confirmado: ${response.user!.emailConfirmedAt != null}');
        return true;
      } else {
        print('🔄 AuthProvider: Login falló - usuario null en respuesta');
        state = state.copyWith(
          isLoading: false,
          error: 'Credenciales incorrectas',
        );
        return false;
      }
    } catch (e) {
      print('🔄 AuthProvider: Error en signIn: $e');
      
      String errorMessage = 'Error al iniciar sesión';
      
      // Manejar errores específicos de Supabase
      if (e.toString().contains('Invalid login credentials')) {
        errorMessage = 'Credenciales incorrectas. Verifica tu correo y contraseña.';
      } else if (e.toString().contains('Email not confirmed')) {
        errorMessage = 'Debes confirmar tu correo electrónico antes de iniciar sesión. Revisa tu bandeja de entrada.';
      } else if (e.toString().contains('User not found')) {
        errorMessage = 'No existe una cuenta con este correo electrónico.';
      } else if (e.toString().contains('Too many requests')) {
        errorMessage = 'Demasiados intentos. Espera unos minutos antes de intentar de nuevo.';
      } else {
        errorMessage = 'Error al iniciar sesión: ${e.toString()}';
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  // Cerrar sesión
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await SupabaseService.signOut();
      state = AuthState();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al cerrar sesión: ${e.toString()}',
      );
    }
  }

  // Actualizar perfil
  Future<bool> updateProfile({
    String? nombre,
    String? telefono,
    String? avatar,
  }) async {
    if (state.user == null) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final usuarioActualizado = await UsuarioRepository.actualizarPerfil(
        nombre: nombre,
        telefono: telefono,
        avatar: avatar,
      );

      if (usuarioActualizado != null) {
        state = state.copyWith(
          usuario: usuarioActualizado,
          isLoading: false,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Error al actualizar el perfil',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error al actualizar el perfil: ${e.toString()}',
      );
      return false;
    }
  }

  // Reenviar email de confirmación
  Future<bool> resendConfirmation({
    required String email,
  }) async {
    print('🔄 AuthProvider: Reenviando email de confirmación para $email');
    state = state.copyWith(isLoading: true, error: null);

    try {
      await SupabaseService.resendConfirmation(email: email);
      
      state = state.copyWith(
        isLoading: false,
        error: null,
      );
      
      print('🔄 AuthProvider: Email de confirmación reenviado exitosamente');
      return true;
    } catch (e) {
      print('🔄 AuthProvider: Error al reenviar confirmación: $e');
      
      String errorMessage = 'Error al reenviar email de confirmación';
      
      if (e.toString().contains('Email rate limit exceeded')) {
        errorMessage = 'Debes esperar antes de solicitar otro email de confirmación.';
      } else {
        errorMessage = 'Error al reenviar email: ${e.toString()}';
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  // Verificar código de email
  Future<bool> verifyEmailCode(String email, String code) async {
    print('🔄 AuthProvider: Iniciando verificación de código para $email');
    state = state.copyWith(isLoading: true, error: null);

    try {
      print('🔄 AuthProvider: Llamando a SupabaseService.verifyEmailCode');
      final response = await SupabaseService.verifyEmailCode(
        email: email,
        token: code,
      );

      print('🔄 AuthProvider: Respuesta de verificación recibida');
      print('🔄 AuthProvider: Usuario verificado: ${response.user != null}');

      if (response.user != null) {
        print('🔄 AuthProvider: Verificación exitosa, actualizando estado');
        await _handleAuthStateChange(response.user!);
        return true;
      } else {
        print('🔄 AuthProvider: Error - verificación falló');
        state = state.copyWith(
          isLoading: false,
          error: 'Código de verificación inválido',
        );
        return false;
      }
    } catch (e) {
      print('🔄 AuthProvider: Error en verificación: $e');
      
      String errorMessage = 'Código incorrecto o expirado';
      
      if (e.toString().contains('invalid_token')) {
        errorMessage = 'Código incorrecto o expirado. Solicita uno nuevo.';
      } else if (e.toString().contains('expired')) {
        errorMessage = 'El código ha expirado. Solicita uno nuevo.';
      } else {
        errorMessage = 'Error al verificar código: ${e.toString()}';
      }
      
      state = state.copyWith(
        isLoading: false,
        error: errorMessage,
      );
      return false;
    }
  }

  // Limpiar error
  void clearError() {
    state = state.copyWith(error: null);
  }
}

// Provider de autenticación
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

// Provider para verificar si el usuario está autenticado
final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});

// Provider para obtener el usuario actual
final currentUserProvider = Provider<Usuario?>((ref) {
  final authState = ref.watch(authProvider);
  return authState.usuario;
});