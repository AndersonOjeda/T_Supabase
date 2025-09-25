import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ErrorHandler {
  // Manejo de errores de Supabase
  static String handleSupabaseError(dynamic error) {
    if (error is AuthException) {
      return _handleAuthError(error);
    } else if (error is PostgrestException) {
      return _handlePostgrestError(error);
    } else if (error is StorageException) {
      return _handleStorageError(error);
    } else {
      return _handleGenericError(error);
    }
  }

  // Errores de autenticación
  static String _handleAuthError(AuthException error) {
    switch (error.message.toLowerCase()) {
      case 'invalid login credentials':
        return 'Credenciales de acceso incorrectas';
      case 'email not confirmed':
        return 'Por favor confirma tu correo electrónico';
      case 'user already registered':
        return 'Este correo electrónico ya está registrado';
      case 'signup disabled':
        return 'El registro está temporalmente deshabilitado';
      case 'email rate limit exceeded':
        return 'Demasiados intentos. Intenta de nuevo más tarde';
      case 'password is too weak':
        return 'La contraseña es muy débil. Debe tener al menos 6 caracteres';
      case 'user not found':
        return 'Usuario no encontrado';
      case 'invalid email':
        return 'Correo electrónico inválido';
      case 'email already exists':
        return 'Este correo electrónico ya está en uso';
      default:
        return 'Error de autenticación: ${error.message}';
    }
  }

  // Errores de base de datos
  static String _handlePostgrestError(PostgrestException error) {
    switch (error.code) {
      case '23505': // Violación de restricción única
        return 'Ya existe un registro con estos datos';
      case '23503': // Violación de clave foránea
        return 'No se puede completar la operación debido a dependencias';
      case '23514': // Violación de restricción de verificación
        return 'Los datos no cumplen con las reglas de validación';
      case '42501': // Permisos insuficientes
        return 'No tienes permisos para realizar esta acción';
      case 'PGRST116': // No se encontraron filas
        return 'No se encontraron datos';
      default:
        return 'Error en la base de datos: ${error.message}';
    }
  }

  // Errores de almacenamiento
  static String _handleStorageError(StorageException error) {
    switch (error.message.toLowerCase()) {
      case 'file not found':
        return 'Archivo no encontrado';
      case 'file too large':
        return 'El archivo es demasiado grande';
      case 'invalid file type':
        return 'Tipo de archivo no válido';
      case 'storage quota exceeded':
        return 'Cuota de almacenamiento excedida';
      default:
        return 'Error de almacenamiento: ${error.message}';
    }
  }

  // Errores genéricos
  static String _handleGenericError(dynamic error) {
    final errorMessage = error.toString().toLowerCase();
    
    if (errorMessage.contains('network') || errorMessage.contains('connection')) {
      return 'Error de conexión. Verifica tu conexión a internet';
    } else if (errorMessage.contains('timeout')) {
      return 'La operación tardó demasiado. Intenta de nuevo';
    } else if (errorMessage.contains('format')) {
      return 'Formato de datos incorrecto';
    } else {
      return 'Ha ocurrido un error inesperado. Intenta de nuevo';
    }
  }

  // Mostrar error en SnackBar
  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final message = handleSupabaseError(error);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[700],
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Mostrar éxito en SnackBar
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[700],
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Mostrar información en SnackBar
  static void showInfoSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.blue[700],
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Cerrar',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }

  // Mostrar diálogo de error
  static void showErrorDialog(BuildContext context, dynamic error, {String? title}) {
    final message = handleSupabaseError(error);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title ?? 'Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  // Validar conexión a internet
  static Future<bool> hasInternetConnection() async {
    try {
      // Intentar hacer una petición simple a Supabase
      await Supabase.instance.client.from('servicios').select('id').limit(1);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Reintentar operación con manejo de errores
  static Future<T?> retryOperation<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration delay = const Duration(seconds: 1),
  }) async {
    int attempts = 0;
    
    while (attempts < maxRetries) {
      try {
        return await operation();
      } catch (e) {
        attempts++;
        
        if (attempts >= maxRetries) {
          rethrow;
        }
        
        // Esperar antes del siguiente intento
        await Future.delayed(delay * attempts);
      }
    }
    
    return null;
  }

  // Logging de errores (para desarrollo)
  static void logError(dynamic error, {String? context, StackTrace? stackTrace}) {
    debugPrint('=== ERROR LOG ===');
    if (context != null) {
      debugPrint('Context: $context');
    }
    debugPrint('Error: $error');
    if (stackTrace != null) {
      debugPrint('Stack Trace: $stackTrace');
    }
    debugPrint('================');
  }
}