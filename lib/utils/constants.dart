import 'package:flutter/material.dart';

class AppConstants {
  // Información de la aplicación
  static const String appName = 'ReservasApp';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Aplicación para gestionar reservas de servicios';

  // Configuración de horarios
  static const int workingStartHour = 8; // 8:00 AM
  static const int workingEndHour = 18; // 6:00 PM
  static const int appointmentDurationMinutes = 30; // Duración mínima de cita
  static const int maxAdvanceBookingDays = 90; // Máximo días para reservar

  // Límites de datos
  static const int maxNameLength = 50;
  static const int maxPhoneLength = 15;
  static const int maxNotesLength = 500;
  static const int maxDescriptionLength = 200;
  static const double maxPrice = 999999.0;
  static const int maxDurationMinutes = 480; // 8 horas

  // Configuración de UI
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double borderRadius = 12.0;
  static const double cardElevation = 2.0;

  // Colores personalizados
  static const Color primaryColor = Color(0xFF2196F3);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color errorColor = Color(0xFFB00020);
  static const Color successColor = Color(0xFF4CAF50);
  static const Color warningColor = Color(0xFFFF9800);
  static const Color infoColor = Color(0xFF2196F3);

  // Estados de cita con colores
  static const Map<String, Color> citaEstadoColors = {
    'pendiente': Color(0xFFFF9800), // Orange
    'confirmada': Color(0xFF4CAF50), // Green
    'cancelada': Color(0xFFB00020), // Red
    'completada': Color(0xFF2196F3), // Blue
  };

  // Iconos para estados de cita
  static const Map<String, IconData> citaEstadoIcons = {
    'pendiente': Icons.schedule,
    'confirmada': Icons.check_circle,
    'cancelada': Icons.cancel,
    'completada': Icons.done_all,
  };

  // Mensajes de la aplicación
  static const String noInternetMessage = 'Sin conexión a internet. Verifica tu conexión.';
  static const String genericErrorMessage = 'Ha ocurrido un error inesperado. Intenta de nuevo.';
  static const String loadingMessage = 'Cargando...';
  static const String noDataMessage = 'No hay datos disponibles';
  static const String successMessage = 'Operación completada exitosamente';

  // Mensajes específicos
  static const String loginSuccessMessage = 'Bienvenido de vuelta';
  static const String registerSuccessMessage = 'Cuenta creada exitosamente';
  static const String logoutSuccessMessage = 'Sesión cerrada exitosamente';
  static const String profileUpdatedMessage = 'Perfil actualizado exitosamente';
  static const String appointmentCreatedMessage = 'Reserva creada exitosamente';
  static const String appointmentCancelledMessage = 'Cita cancelada exitosamente';
  static const String appointmentUpdatedMessage = 'Cita actualizada exitosamente';

  // Configuración de animaciones
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);

  // Configuración de red
  static const Duration networkTimeout = Duration(seconds: 30);
  static const int maxRetryAttempts = 3;
  static const Duration retryDelay = Duration(seconds: 1);

  // Formatos de fecha y hora
  static const String dateFormat = 'dd/MM/yyyy';
  static const String timeFormat = 'HH:mm';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String fullDateFormat = 'EEEE, dd MMMM yyyy';

  // Configuración de imágenes
  static const String defaultAvatarUrl = 'https://via.placeholder.com/150';
  static const String defaultServiceImageUrl = 'https://via.placeholder.com/300x200';
  static const List<String> allowedImageExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];

  // Configuración de validación
  static const int minPasswordLength = 6;
  static const int minNameLength = 2;
  static const int minPhoneLength = 8;

  // Horarios disponibles (en formato 24 horas)
  static const List<String> availableTimeSlots = [
    '08:00', '08:30', '09:00', '09:30', '10:00', '10:30',
    '11:00', '11:30', '12:00', '12:30', '13:00', '13:30',
    '14:00', '14:30', '15:00', '15:30', '16:00', '16:30',
    '17:00', '17:30',
  ];

  // Días de la semana (para configuración de horarios)
  static const List<String> weekDays = [
    'Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'
  ];

  // Configuración de paginación
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Configuración de caché
  static const Duration cacheExpiration = Duration(minutes: 15);

  // URLs y endpoints (para futuras integraciones)
  static const String termsOfServiceUrl = 'https://example.com/terms';
  static const String privacyPolicyUrl = 'https://example.com/privacy';
  static const String supportEmail = 'support@reservasapp.com';
  static const String supportPhone = '+1234567890';

  // Configuración de notificaciones
  static const String defaultNotificationTitle = 'ReservasApp';
  static const String appointmentReminderTitle = 'Recordatorio de Cita';
  static const String appointmentConfirmationTitle = 'Cita Confirmada';

  // Configuración de búsqueda
  static const int minSearchLength = 2;
  static const Duration searchDebounceDelay = Duration(milliseconds: 500);

  // Configuración de filtros
  static const double minPriceFilter = 0.0;
  static const double maxPriceFilter = 10000.0;
  static const int minDurationFilter = 15; // minutos
  static const int maxDurationFilter = 480; // minutos (8 horas)
}