import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/cita.dart';
import '../repositories/cita_repository.dart';

// Provider para obtener citas futuras del usuario
final citasFuturasProvider = FutureProvider.family<List<Cita>, String>((ref, userId) async {
  return CitaRepository.obtenerCitasFuturas();
});

// Provider para obtener todas las citas del usuario
final citasUsuarioProvider = FutureProvider.family<List<Cita>, String>((ref, userId) async {
  return CitaRepository.obtenerCitasUsuario();
});

// Provider para obtener una cita específica por ID
final citaProvider = FutureProvider.family<Cita?, String>((ref, citaId) async {
  return CitaRepository.obtenerPorId(citaId);
});

// Provider para verificar conflictos de horario
final verificarConflictoProvider = FutureProvider.family<bool, Map<String, dynamic>>((ref, params) async {
  return CitaRepository.verificarConflictoHorario(
    params['fechaHora'] as DateTime,
    params['servicioId'] as String,
  );
});

// Provider para obtener horarios disponibles
final horariosDisponiblesProvider = FutureProvider.family<List<DateTime>, Map<String, dynamic>>((ref, params) async {
  return CitaRepository.obtenerHorariosDisponibles(
    params['fecha'] as DateTime,
    params['servicioId'] as String,
  );
});

// Estado para crear una nueva cita
class CrearCitaState {
  final bool isLoading;
  final String? error;
  final Cita? citaCreada;

  const CrearCitaState({
    this.isLoading = false,
    this.error,
    this.citaCreada,
  });

  CrearCitaState copyWith({
    bool? isLoading,
    String? error,
    Cita? citaCreada,
  }) {
    return CrearCitaState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      citaCreada: citaCreada ?? this.citaCreada,
    );
  }
}

// Notifier para crear citas
class CrearCitaNotifier extends StateNotifier<CrearCitaState> {
  CrearCitaNotifier() : super(const CrearCitaState());

  Future<bool> crearCita({
    required String usuarioId,
    required String servicioId,
    required DateTime fechaHora,
    String? notas,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Verificar conflicto de horario
      final hayConflicto = await CitaRepository.verificarConflictoHorario(fechaHora, servicioId);
      if (hayConflicto) {
        state = state.copyWith(
          isLoading: false,
          error: 'El horario seleccionado no está disponible',
        );
        return false;
      }

      // Crear la cita
      final cita = await CitaRepository.crear(
        servicioId: servicioId,
        fechaHora: fechaHora,
        notas: notas,
      );

      state = state.copyWith(
        isLoading: false,
        citaCreada: cita,
      );

      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void limpiarEstado() {
    state = const CrearCitaState();
  }
}

// Provider para crear citas
final crearCitaProvider = StateNotifierProvider<CrearCitaNotifier, CrearCitaState>((ref) {
  return CrearCitaNotifier();
});

// Estado para actualizar citas
class ActualizarCitaState {
  final bool isLoading;
  final String? error;
  final bool success;

  const ActualizarCitaState({
    this.isLoading = false,
    this.error,
    this.success = false,
  });

  ActualizarCitaState copyWith({
    bool? isLoading,
    String? error,
    bool? success,
  }) {
    return ActualizarCitaState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      success: success ?? this.success,
    );
  }
}

// Notifier para actualizar citas
class ActualizarCitaNotifier extends StateNotifier<ActualizarCitaState> {
  ActualizarCitaNotifier() : super(const ActualizarCitaState());

  Future<bool> cancelarCita(String citaId) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await CitaRepository.cancelar(citaId);
      state = state.copyWith(isLoading: false, success: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> reprogramarCita(String citaId, DateTime nuevaFechaHora) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await CitaRepository.reprogramar(citaId, nuevaFechaHora);
      state = state.copyWith(isLoading: false, success: true);
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void limpiarEstado() {
    state = const ActualizarCitaState();
  }
}

// Provider para actualizar citas
final actualizarCitaProvider = StateNotifierProvider<ActualizarCitaNotifier, ActualizarCitaState>((ref) {
  return ActualizarCitaNotifier();
});