import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/servicio.dart';
import '../repositories/servicio_repository.dart';

// Provider para obtener todos los servicios
final serviciosProvider = FutureProvider<List<Servicio>>((ref) async {
  return ServicioRepository.obtenerTodos();
});

// Provider para buscar servicios por nombre
final buscarServiciosProvider = FutureProvider.family<List<Servicio>, String>((ref, query) async {
  if (query.isEmpty) {
    return ref.read(serviciosProvider.future);
  }
  
  return ServicioRepository.buscarPorNombre(query);
});

// Provider para filtrar servicios por precio
final filtrarServiciosPorPrecioProvider = FutureProvider.family<List<Servicio>, Map<String, double>>((ref, filtros) async {
  return ServicioRepository.obtenerPorRangoPrecio(
    precioMinimo: filtros['min'],
    precioMaximo: filtros['max'],
  );
});

// Provider para obtener un servicio específico por ID
final servicioProvider = FutureProvider.family<Servicio?, String>((ref, id) async {
  return ServicioRepository.obtenerPorId(id);
});

// Estado para la búsqueda de servicios
class ServicioBusquedaState {
  final String query;
  final double? precioMin;
  final double? precioMax;
  final int? duracionMin;
  final int? duracionMax;

  const ServicioBusquedaState({
    this.query = '',
    this.precioMin,
    this.precioMax,
    this.duracionMin,
    this.duracionMax,
  });

  ServicioBusquedaState copyWith({
    String? query,
    double? precioMin,
    double? precioMax,
    int? duracionMin,
    int? duracionMax,
  }) {
    return ServicioBusquedaState(
      query: query ?? this.query,
      precioMin: precioMin ?? this.precioMin,
      precioMax: precioMax ?? this.precioMax,
      duracionMin: duracionMin ?? this.duracionMin,
      duracionMax: duracionMax ?? this.duracionMax,
    );
  }
}

// Notifier para manejar la búsqueda de servicios
class ServicioBusquedaNotifier extends StateNotifier<ServicioBusquedaState> {
  ServicioBusquedaNotifier() : super(const ServicioBusquedaState());

  void actualizarQuery(String query) {
    state = state.copyWith(query: query);
  }

  void actualizarFiltrosPrecio(double? min, double? max) {
    state = state.copyWith(precioMin: min, precioMax: max);
  }

  void actualizarFiltrosDuracion(int? min, int? max) {
    state = state.copyWith(duracionMin: min, duracionMax: max);
  }

  void limpiarFiltros() {
    state = const ServicioBusquedaState();
  }
}

// Provider para el estado de búsqueda
final servicioBusquedaProvider = StateNotifierProvider<ServicioBusquedaNotifier, ServicioBusquedaState>((ref) {
  return ServicioBusquedaNotifier();
});

// Provider para servicios filtrados
final serviciosFiltradosProvider = FutureProvider<List<Servicio>>((ref) async {
  final busqueda = ref.watch(servicioBusquedaProvider);

  List<Servicio> servicios = await ServicioRepository.obtenerTodos();

  // Filtrar por query de búsqueda
  if (busqueda.query.isNotEmpty) {
    servicios = await ServicioRepository.buscarPorNombre(busqueda.query);
  }

  // Filtrar por precio
  if (busqueda.precioMin != null || busqueda.precioMax != null) {
    servicios = servicios.where((servicio) {
      final precio = servicio.precio;
      final cumplePrecioMin = busqueda.precioMin == null || precio >= busqueda.precioMin!;
      final cumplePrecioMax = busqueda.precioMax == null || precio <= busqueda.precioMax!;
      return cumplePrecioMin && cumplePrecioMax;
    }).toList();
  }

  // Filtrar por duración
  if (busqueda.duracionMin != null || busqueda.duracionMax != null) {
    servicios = servicios.where((servicio) {
      final duracion = servicio.duracionMinutos;
      final cumpleDuracionMin = busqueda.duracionMin == null || duracion >= busqueda.duracionMin!;
      final cumpleDuracionMax = busqueda.duracionMax == null || duracion <= busqueda.duracionMax!;
      return cumpleDuracionMin && cumpleDuracionMax;
    }).toList();
  }

  return servicios;
});