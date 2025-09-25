import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/servicio.dart';
import '../../providers/auth_provider.dart';
import '../../providers/servicio_provider.dart';
import '../../providers/cita_provider.dart';

class CrearReservaScreen extends ConsumerStatefulWidget {
  final String? servicioId;

  const CrearReservaScreen({
    super.key,
    this.servicioId,
  });

  @override
  ConsumerState<CrearReservaScreen> createState() => _CrearReservaScreenState();
}

class _CrearReservaScreenState extends ConsumerState<CrearReservaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notasController = TextEditingController();
  
  Servicio? _servicioSeleccionado;
  DateTime? _fechaSeleccionada;
  TimeOfDay? _horaSeleccionada;
  List<DateTime> _horariosDisponibles = [];
  bool _cargandoHorarios = false;

  @override
  void initState() {
    super.initState();
    if (widget.servicioId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _cargarServicio();
      });
    }
  }

  @override
  void dispose() {
    _notasController.dispose();
    super.dispose();
  }

  void _cargarServicio() async {
    if (widget.servicioId != null) {
      final servicioAsync = ref.read(servicioProvider(widget.servicioId!));
      servicioAsync.when(
        data: (servicio) {
          if (servicio != null) {
            setState(() {
              _servicioSeleccionado = servicio;
            });
          }
        },
        loading: () {},
        error: (error, stack) {},
      );
    }
  }

  Future<void> _seleccionarFecha() async {
    final fechaActual = DateTime.now();
    final fechaMaxima = fechaActual.add(const Duration(days: 90));

    final fecha = await showDatePicker(
      context: context,
      initialDate: fechaActual,
      firstDate: fechaActual,
      lastDate: fechaMaxima,
      locale: const Locale('es', 'ES'),
      helpText: 'Seleccionar fecha',
      cancelText: 'Cancelar',
      confirmText: 'Confirmar',
    );

    if (fecha != null) {
      setState(() {
        _fechaSeleccionada = fecha;
        _horaSeleccionada = null;
      });
      await _cargarHorariosDisponibles();
    }
  }

  Future<void> _cargarHorariosDisponibles() async {
    if (_servicioSeleccionado == null || _fechaSeleccionada == null) return;

    setState(() {
      _cargandoHorarios = true;
    });

    try {
      final horarios = await ref.read(horariosDisponiblesProvider({
        'servicioId': _servicioSeleccionado!.id,
        'fecha': _fechaSeleccionada!,
      }).future);

      setState(() {
        _horariosDisponibles = horarios;
        _cargandoHorarios = false;
      });
    } catch (e) {
      setState(() {
        _cargandoHorarios = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al cargar horarios: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _crearReserva() async {
    if (!_formKey.currentState!.validate()) return;
    if (_servicioSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona un servicio'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (_fechaSeleccionada == null || _horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor selecciona fecha y hora'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final usuario = ref.read(authProvider).usuario;
    if (usuario == null) return;

    final fechaHora = DateTime(
      _fechaSeleccionada!.year,
      _fechaSeleccionada!.month,
      _fechaSeleccionada!.day,
      _horaSeleccionada!.hour,
      _horaSeleccionada!.minute,
    );

    final success = await ref.read(crearCitaProvider.notifier).crearCita(
      usuarioId: usuario.id,
      servicioId: _servicioSeleccionado!.id,
      fechaHora: fechaHora,
      notas: _notasController.text.trim().isEmpty ? null : _notasController.text.trim(),
    );

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Reserva creada exitosamente'),
          backgroundColor: Colors.green,
        ),
      );
      context.go('/reservas');
    } else if (mounted) {
      final error = ref.read(crearCitaProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al crear la reserva: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final serviciosAsync = ref.watch(serviciosProvider);
    final crearCitaState = ref.watch(crearCitaProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Reserva'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Selección de servicio
              Text(
                'Servicio',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              serviciosAsync.when(
                data: (servicios) => _buildSelectorServicio(servicios),
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Text(
                  'Error al cargar servicios: $error',
                  style: TextStyle(color: Colors.red[700]),
                ),
              ),

              const SizedBox(height: 24),

              // Información del servicio seleccionado
              if (_servicioSeleccionado != null) ...[
                _buildInfoServicio(),
                const SizedBox(height: 24),
              ],

              // Selección de fecha
              Text(
                'Fecha',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              _buildSelectorFecha(),

              const SizedBox(height: 24),

              // Selección de hora
              if (_fechaSeleccionada != null) ...[
                Text(
                  'Hora',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                _buildSelectorHora(),
                const SizedBox(height: 24),
              ],

              // Notas adicionales
              Text(
                'Notas adicionales (opcional)',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notasController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Agrega cualquier información adicional...',
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 32),

              // Botón de crear reserva
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: crearCitaState.isLoading ? null : _crearReserva,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: crearCitaState.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text('Crear Reserva'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectorServicio(List<Servicio> servicios) {
    return DropdownButtonFormField<Servicio>(
      initialValue: _servicioSeleccionado,
      decoration: const InputDecoration(
        border: OutlineInputBorder(),
        hintText: 'Selecciona un servicio',
      ),
      items: servicios.map((servicio) {
        return DropdownMenuItem(
          value: servicio,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                servicio.nombre,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                '\$${servicio.precio.toStringAsFixed(0)} - ${servicio.duracionFormateada}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        );
      }).toList(),
      onChanged: (servicio) {
        setState(() {
          _servicioSeleccionado = servicio;
          _fechaSeleccionada = null;
          _horaSeleccionada = null;
          _horariosDisponibles = [];
        });
      },
      validator: (value) {
        if (value == null) {
          return 'Por favor selecciona un servicio';
        }
        return null;
      },
    );
  }

  Widget _buildInfoServicio() {
    final servicio = _servicioSeleccionado!;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              servicio.nombre,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              servicio.descripcion,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Colors.green[600],
                ),
                const SizedBox(width: 4),
                Text(
                  '\$${servicio.precio.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.timer,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  servicio.duracionFormateada,
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorFecha() {
    final dateFormat = DateFormat('dd/MM/yyyy');

    return InkWell(
      onTap: _servicioSeleccionado != null ? _seleccionarFecha : null,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Row(
          children: [
            Icon(
              Icons.calendar_today,
              color: _servicioSeleccionado != null ? Colors.grey[700] : Colors.grey[400],
            ),
            const SizedBox(width: 12),
            Text(
              _fechaSeleccionada != null
                  ? dateFormat.format(_fechaSeleccionada!)
                  : 'Seleccionar fecha',
              style: TextStyle(
                color: _fechaSeleccionada != null ? Colors.black : Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectorHora() {
    if (_cargandoHorarios) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_horariosDisponibles.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[400]!),
          borderRadius: BorderRadius.circular(4),
        ),
        child: const Text(
          'No hay horarios disponibles para esta fecha',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final timeFormat = DateFormat('HH:mm');

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _horariosDisponibles.map((horario) {
        final timeOfDay = TimeOfDay.fromDateTime(horario);
        final isSelected = _horaSeleccionada == timeOfDay;

        return FilterChip(
          label: Text(timeFormat.format(horario)),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _horaSeleccionada = selected ? timeOfDay : null;
            });
          },
        );
      }).toList(),
    );
  }
}