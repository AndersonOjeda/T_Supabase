wimport 'dart:async' as async;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'constants.dart';

class Helpers {
  // Formatear fecha
  static String formatDate(DateTime date, {String? format}) {
    final formatter = DateFormat(format ?? AppConstants.dateFormat, 'es_ES');
    return formatter.format(date);
  }

  // Formatear hora
  static String formatTime(DateTime time, {String? format}) {
    final formatter = DateFormat(format ?? AppConstants.timeFormat, 'es_ES');
    return formatter.format(time);
  }

  // Formatear fecha y hora
  static String formatDateTime(DateTime dateTime, {String? format}) {
    final formatter = DateFormat(format ?? AppConstants.dateTimeFormat, 'es_ES');
    return formatter.format(dateTime);
  }

  // Formatear precio
  static String formatPrice(double price, {String currency = '\$'}) {
    final formatter = NumberFormat.currency(
      symbol: currency,
      decimalDigits: 0,
      locale: 'es_ES',
    );
    return formatter.format(price);
  }

  // Formatear duración en minutos a texto legible
  static String formatDuration(int minutes) {
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = minutes ~/ 60;
      final remainingMinutes = minutes % 60;
      
      if (remainingMinutes == 0) {
        return '${hours}h';
      } else {
        return '${hours}h ${remainingMinutes}min';
      }
    }
  }

  // Obtener iniciales del nombre
  static String getInitials(String name) {
    if (name.isEmpty) return 'U';
    
    final words = name.trim().split(' ');
    if (words.length == 1) {
      return words[0][0].toUpperCase();
    } else {
      return '${words[0][0]}${words[1][0]}'.toUpperCase();
    }
  }

  // Validar si una fecha es hoy
  static bool isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year && 
           date.month == now.month && 
           date.day == now.day;
  }

  // Validar si una fecha es mañana
  static bool isTomorrow(DateTime date) {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return date.year == tomorrow.year && 
           date.month == tomorrow.month && 
           date.day == tomorrow.day;
  }

  // Obtener texto relativo de fecha (hoy, mañana, etc.)
  static String getRelativeDateText(DateTime date) {
    if (isToday(date)) {
      return 'Hoy';
    } else if (isTomorrow(date)) {
      return 'Mañana';
    } else {
      return formatDate(date);
    }
  }

  // Generar horarios disponibles para un día
  static List<DateTime> generateTimeSlots(DateTime date) {
    final slots = <DateTime>[];
    
    for (final timeString in AppConstants.availableTimeSlots) {
      final timeParts = timeString.split(':');
      final hour = int.parse(timeParts[0]);
      final minute = int.parse(timeParts[1]);
      
      final slot = DateTime(date.year, date.month, date.day, hour, minute);
      
      // Solo agregar slots futuros si es hoy
      if (isToday(date)) {
        if (slot.isAfter(DateTime.now().add(const Duration(hours: 1)))) {
          slots.add(slot);
        }
      } else {
        slots.add(slot);
      }
    }
    
    return slots;
  }

  // Validar si un horario está en horas de trabajo
  static bool isWorkingHour(TimeOfDay time) {
    return time.hour >= AppConstants.workingStartHour && 
           time.hour < AppConstants.workingEndHour;
  }

  // Convertir TimeOfDay a DateTime
  static DateTime timeOfDayToDateTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  // Convertir DateTime a TimeOfDay
  static TimeOfDay dateTimeToTimeOfDay(DateTime dateTime) {
    return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
  }

  // Capitalizar primera letra
  static String capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }

  // Limpiar número de teléfono
  static String cleanPhoneNumber(String phone) {
    return phone.replaceAll(RegExp(r'[^\d]'), '');
  }

  // Formatear número de teléfono
  static String formatPhoneNumber(String phone) {
    final cleaned = cleanPhoneNumber(phone);
    if (cleaned.length >= 10) {
      return '${cleaned.substring(0, 3)}-${cleaned.substring(3, 6)}-${cleaned.substring(6)}';
    }
    return phone;
  }

  // Validar URL
  static bool isValidUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }

  // Obtener color para estado de cita
  static Color getStatusColor(String status) {
    return AppConstants.citaEstadoColors[status.toLowerCase()] ?? Colors.grey;
  }

  // Obtener icono para estado de cita
  static IconData getStatusIcon(String status) {
    return AppConstants.citaEstadoIcons[status.toLowerCase()] ?? Icons.help;
  }

  // Calcular edad desde fecha de nacimiento
  static int calculateAge(DateTime birthDate) {
    final now = DateTime.now();
    int age = now.year - birthDate.year;
    
    if (now.month < birthDate.month || 
        (now.month == birthDate.month && now.day < birthDate.day)) {
      age--;
    }
    
    return age;
  }

  // Generar ID único simple
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  // Debounce para búsquedas
  static void debounce(VoidCallback callback, {Duration delay = AppConstants.searchDebounceDelay}) {
    DebounceTimer.start(delay, callback);
  }

  // Mostrar diálogo de confirmación
  static Future<bool> showConfirmDialog(
    BuildContext context, {
    required String title,
    required String content,
    String confirmText = 'Confirmar',
    String cancelText = 'Cancelar',
    Color? confirmColor,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(cancelText),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: confirmColor != null
                ? ElevatedButton.styleFrom(backgroundColor: confirmColor)
                : null,
            child: Text(confirmText),
          ),
        ],
      ),
    );
    
    return result ?? false;
  }

  // Mostrar selector de fecha
  static Future<DateTime?> showDatePickerDialog(
    BuildContext context, {
    DateTime? initialDate,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final now = DateTime.now();
    
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? now,
      firstDate: firstDate ?? now,
      lastDate: lastDate ?? now.add(Duration(days: AppConstants.maxAdvanceBookingDays)),
      locale: const Locale('es', 'ES'),
      helpText: 'Seleccionar fecha',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );
  }

  // Mostrar selector de hora
  static Future<TimeOfDay?> showTimePickerDialog(
    BuildContext context, {
    TimeOfDay? initialTime,
  }) async {
    return await showTimePicker(
      context: context,
      initialTime: initialTime ?? TimeOfDay.now(),
      helpText: 'Seleccionar hora',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );
  }

  // Validar si el dispositivo está en modo oscuro
  static bool isDarkMode(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  // Obtener color de texto basado en el fondo
  static Color getTextColorForBackground(Color backgroundColor) {
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  // Truncar texto con puntos suspensivos
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  // Validar si es fin de semana
  static bool isWeekend(DateTime date) {
    return date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;
  }

  // Obtener próximo día hábil
  static DateTime getNextWorkingDay(DateTime date) {
    DateTime nextDay = date.add(const Duration(days: 1));
    
    while (isWeekend(nextDay)) {
      nextDay = nextDay.add(const Duration(days: 1));
    }
    
    return nextDay;
  }
}

// Extensión para DateTime
extension DateTimeExtension on DateTime {
  bool get isToday => Helpers.isToday(this);
  bool get isTomorrow => Helpers.isTomorrow(this);
  bool get isWeekend => Helpers.isWeekend(this);
  String get relativeText => Helpers.getRelativeDateText(this);
}

// Extensión para String
extension StringExtension on String {
  String get capitalized => Helpers.capitalize(this);
  String truncate(int maxLength) => Helpers.truncateText(this, maxLength);
}

// Timer para debounce
class DebounceTimer {
  static async.Timer? _timer;
  
  static void cancel() {
    _timer?.cancel();
  }
  
  static void start(Duration duration, VoidCallback callback) {
    cancel();
    _timer = async.Timer(duration, callback);
  }
}