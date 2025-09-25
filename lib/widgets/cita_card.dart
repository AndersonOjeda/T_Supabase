import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/cita.dart';
import '../models/servicio.dart';
import '../providers/servicio_provider.dart';
import '../providers/cita_provider.dart';

class CitaCard extends ConsumerWidget {
  final Cita cita;
  final VoidCallback? onCancelar;
  final VoidCallback? onReprogramar;
  final bool esHistorial;

  const CitaCard({
    super.key,
    required this.cita,
    this.onCancelar,
    this.onReprogramar,
    this.esHistorial = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final servicioAsync = ref.watch(servicioProvider(cita.servicioId));
    final actualizarCitaState = ref.watch(actualizarCitaProvider);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: servicioAsync.when(
        data: (servicio) => _buildCitaContent(
          context,
          ref,
          servicio,
          actualizarCitaState,
        ),
        loading: () => const Padding(
          padding: EdgeInsets.all(16),
          child: Center(
            child: CircularProgressIndicator(),
          ),
        ),
        error: (error, stack) => Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Error al cargar el servicio: $error',
            style: TextStyle(color: Colors.red[700]),
          ),
        ),
      ),
    );
  }

  Widget _buildCitaContent(
    BuildContext context,
    WidgetRef ref,
    Servicio? servicio,
    ActualizarCitaState actualizarState,
  ) {
    final theme = Theme.of(context);
    final dateFormat = DateFormat('dd/MM/yyyy');
    final timeFormat = DateFormat('HH:mm');

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con estado
          Row(
            children: [
              Expanded(
                child: Text(
                  servicio?.nombre ?? 'Servicio no encontrado',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              _buildEstadoChip(context),
            ],
          ),
          const SizedBox(height: 8),

          // Fecha y hora
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                dateFormat.format(cita.fechaHora),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(width: 16),
              Icon(
                Icons.access_time,
                size: 16,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                timeFormat.format(cita.fechaHora),
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),

          if (servicio != null) ...[
            const SizedBox(height: 8),
            // Duración y precio
            Row(
              children: [
                Icon(
                  Icons.timer,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Text(
                  servicio.duracionFormateada,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.attach_money,
                  size: 16,
                  color: Colors.green[600],
                ),
                const SizedBox(width: 4),
                Text(
                  '\$${servicio.precio.toStringAsFixed(0)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: Colors.green[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],

          // Notas si existen
          if (cita.notas != null && cita.notas!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.note,
                  size: 16,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    cita.notas!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ],

          // Botones de acción
          if (!esHistorial && cita.puedeSerCancelada) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (cita.estado == EstadoCita.confirmada) ...[
                  TextButton.icon(
                    onPressed: actualizarState.isLoading ? null : () => _mostrarDialogoReprogramar(context, ref),
                    icon: const Icon(Icons.schedule, size: 16),
                    label: const Text('Reprogramar'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                TextButton.icon(
                  onPressed: actualizarState.isLoading ? null : () => _mostrarDialogoCancelar(context, ref),
                  icon: const Icon(Icons.cancel, size: 16),
                  label: actualizarState.isLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Cancelar'),
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red[700],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEstadoChip(BuildContext context) {
    Color backgroundColor;
    Color textColor;
    IconData icon;

    switch (cita.estado) {
      case EstadoCita.pendiente:
        backgroundColor = Colors.orange[100]!;
        textColor = Colors.orange[800]!;
        icon = Icons.schedule;
        break;
      case EstadoCita.confirmada:
        backgroundColor = Colors.green[100]!;
        textColor = Colors.green[800]!;
        icon = Icons.check_circle;
        break;
      case EstadoCita.cancelada:
        backgroundColor = Colors.red[100]!;
        textColor = Colors.red[800]!;
        icon = Icons.cancel;
        break;
      case EstadoCita.completada:
        backgroundColor = Colors.blue[100]!;
        textColor = Colors.blue[800]!;
        icon = Icons.done_all;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            cita.estadoTexto,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoCancelar(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancelar Cita'),
        content: const Text(
          '¿Estás seguro de que deseas cancelar esta cita? Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await ref.read(actualizarCitaProvider.notifier).cancelarCita(cita.id);
              
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cita cancelada exitosamente'),
                    backgroundColor: Colors.green,
                  ),
                );
                onCancelar?.call();
              } else if (context.mounted) {
                final error = ref.read(actualizarCitaProvider).error;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al cancelar la cita: $error'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoReprogramar(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reprogramar Cita'),
        content: const Text(
          'La funcionalidad de reprogramación estará disponible próximamente.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }
}