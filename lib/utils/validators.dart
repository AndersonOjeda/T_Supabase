import 'package:flutter/material.dart';

class Validators {
  // Validación de email
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El correo electrónico es requerido';
    }
    
    final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');
    if (!emailRegex.hasMatch(value.trim())) {
      return 'Ingresa un correo electrónico válido';
    }
    
    return null;
  }

  // Validación de contraseña
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'La contraseña es requerida';
    }
    
    if (value.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres';
    }
    
    return null;
  }

  // Validación de confirmación de contraseña
  static String? confirmPassword(String? value, String? originalPassword) {
    if (value == null || value.isEmpty) {
      return 'Confirma tu contraseña';
    }
    
    if (value != originalPassword) {
      return 'Las contraseñas no coinciden';
    }
    
    return null;
  }

  // Validación de nombre
  static String? name(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El nombre es requerido';
    }
    
    if (value.trim().length < 2) {
      return 'El nombre debe tener al menos 2 caracteres';
    }
    
    if (value.trim().length > 50) {
      return 'El nombre no puede tener más de 50 caracteres';
    }
    
    // Verificar que solo contenga letras y espacios
    final nameRegex = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]+$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'El nombre solo puede contener letras y espacios';
    }
    
    return null;
  }

  // Validación de teléfono
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Teléfono es opcional
    }
    
    // Remover espacios y caracteres especiales
    final cleanPhone = value.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanPhone.length < 8) {
      return 'El teléfono debe tener al menos 8 dígitos';
    }
    
    if (cleanPhone.length > 15) {
      return 'El teléfono no puede tener más de 15 dígitos';
    }
    
    return null;
  }

  // Validación de precio
  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'El precio es requerido';
    }
    
    final price = double.tryParse(value.trim());
    if (price == null) {
      return 'Ingresa un precio válido';
    }
    
    if (price <= 0) {
      return 'El precio debe ser mayor a 0';
    }
    
    if (price > 999999) {
      return 'El precio no puede ser mayor a 999,999';
    }
    
    return null;
  }

  // Validación de duración en minutos
  static String? duration(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'La duración es requerida';
    }
    
    final duration = int.tryParse(value.trim());
    if (duration == null) {
      return 'Ingresa una duración válida en minutos';
    }
    
    if (duration <= 0) {
      return 'La duración debe ser mayor a 0 minutos';
    }
    
    if (duration > 480) { // 8 horas máximo
      return 'La duración no puede ser mayor a 480 minutos (8 horas)';
    }
    
    return null;
  }

  // Validación de notas/comentarios
  static String? notes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // Las notas son opcionales
    }
    
    if (value.trim().length > 500) {
      return 'Las notas no pueden tener más de 500 caracteres';
    }
    
    return null;
  }

  // Validación de fecha futura
  static String? futureDate(DateTime? value) {
    if (value == null) {
      return 'La fecha es requerida';
    }
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selectedDate = DateTime(value.year, value.month, value.day);
    
    if (selectedDate.isBefore(today)) {
      return 'La fecha debe ser hoy o en el futuro';
    }
    
    // Máximo 90 días en el futuro
    final maxDate = today.add(const Duration(days: 90));
    if (selectedDate.isAfter(maxDate)) {
      return 'La fecha no puede ser más de 90 días en el futuro';
    }
    
    return null;
  }

  // Validación de hora de trabajo
  static String? workingHours(TimeOfDay? value) {
    if (value == null) {
      return 'La hora es requerida';
    }
    
    // Horario de trabajo: 8:00 AM a 6:00 PM
    const startHour = 8;
    const endHour = 18;
    
    if (value.hour < startHour || value.hour >= endHour) {
      return 'La hora debe estar entre 8:00 AM y 6:00 PM';
    }
    
    return null;
  }

  // Validación de URL de imagen
  static String? imageUrl(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null; // La imagen es opcional
    }
    
    try {
      final uri = Uri.parse(value.trim());
      if (!uri.hasScheme || (!uri.scheme.startsWith('http'))) {
        return 'Ingresa una URL válida';
      }
      
      // Verificar extensiones de imagen comunes
      final path = uri.path.toLowerCase();
      final validExtensions = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.svg'];
      final hasValidExtension = validExtensions.any((ext) => path.endsWith(ext));
      
      if (!hasValidExtension) {
        return 'La URL debe apuntar a una imagen válida';
      }
      
      return null;
    } catch (e) {
      return 'Ingresa una URL válida';
    }
  }
}