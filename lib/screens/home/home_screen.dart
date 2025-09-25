import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/servicio_provider.dart';
import '../../models/servicio.dart';
import '../../widgets/servicio_card.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/search_bar_widget.dart';
import '../../services/supabase_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final serviciosFiltrados = ref.watch(serviciosFiltradosProvider);
    final busquedaState = ref.watch(servicioBusquedaProvider);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar personalizado con gradiente
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'StyleHub',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFE91E63),
                      Color(0xFF9C27B0),
                      Color(0xFF673AB7),
                    ],
                  ),
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -50,
                      child: Container(
                        width: 200,
                        height: 200,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    Positioned(
                      left: -30,
                      bottom: -30,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                    ),
                    const Positioned(
                      right: 20,
                      bottom: 20,
                      child: Icon(
                        Icons.content_cut,
                        size: 60,
                        color: Colors.white24,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.person, color: Colors.white),
                onPressed: () => context.go('/profile'),
              ),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                onSelected: (value) {
                  if (value == 'logout') {
                    ref.read(authProvider.notifier).signOut();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'logout',
                    child: Row(
                      children: [
                        Icon(Icons.logout),
                        SizedBox(width: 8),
                        Text('Cerrar Sesión'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Sección de bienvenida
          SliverToBoxAdapter(
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '¡Hola ${authState.usuario?.email?.split('@')[0] ?? 'Usuario'}! 👋',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Descubre nuestros servicios de belleza',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Barra de búsqueda mejorada
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (query) {
                  ref.read(servicioBusquedaProvider.notifier).actualizarQuery(query);
                },
                decoration: InputDecoration(
                  hintText: 'Buscar servicios...',
                  prefixIcon: const Icon(Icons.search, color: Color(0xFFE91E63)),
                  suffixIcon: IconButton(
                    icon: Icon(
                      Icons.tune,
                      color: _tienesFiltrosActivos(busquedaState) 
                        ? const Color(0xFFE91E63) 
                        : Colors.grey,
                    ),
                    onPressed: () => _mostrarFiltros(context),
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
              ),
            ),
          ),

          // Categorías rápidas
          SliverToBoxAdapter(
            child: Container(
              height: 120,
              margin: const EdgeInsets.symmetric(vertical: 10),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildCategoryCard('Cortes', Icons.content_cut, const Color(0xFFE91E63)),
                  _buildCategoryCard('Coloración', Icons.palette, const Color(0xFF9C27B0)),
                  _buildCategoryCard('Tratamientos', Icons.spa, const Color(0xFF00BCD4)),
                  _buildCategoryCard('Peinados', Icons.brush, const Color(0xFFFF9800)),
                  _buildCategoryCard('Barba', Icons.face, const Color(0xFF4CAF50)),
                ],
              ),
            ),
          ),

          // Título de servicios
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Nuestros Servicios',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      // Mostrar todos los servicios
                    },
                    child: const Text('Ver todos'),
                  ),
                ],
              ),
            ),
          ),

          // Lista de servicios
          serviciosFiltrados.when(
            data: (servicios) {
              if (servicios.isEmpty) {
                return SliverToBoxAdapter(child: _buildEmptyState());
              }
              
              return SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final servicio = servicios[index];
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      child: _buildModernServiceCard(servicio),
                    );
                  },
                  childCount: servicios.length,
                ),
              );
            },
            loading: () => const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(50),
                  child: CircularProgressIndicator(),
                ),
              ),
            ),
            error: (error, stack) => SliverToBoxAdapter(
              child: _buildErrorState(error),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: "datos_prueba",
            onPressed: _mostrarDatosPrueba,
            backgroundColor: Colors.green,
            child: const Icon(Icons.data_usage),
            tooltip: 'Datos de Prueba',
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            heroTag: "reservas",
            onPressed: () => context.go('/reservas'),
            child: const Icon(Icons.calendar_today),
            tooltip: 'Mis Reservas',
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'No se encontraron servicios',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Intenta ajustar los filtros de búsqueda',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              _searchController.clear();
              ref.read(servicioBusquedaProvider.notifier).limpiarFiltros();
            },
            child: const Text('Limpiar filtros'),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(Object error) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar servicios',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.red[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error.toString(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              ref.invalidate(serviciosFiltradosProvider);
            },
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: 0,
        selectedItemColor: const Color(0xFFE91E63),
        unselectedItemColor: Colors.grey[600],
        backgroundColor: Colors.white,
        elevation: 0,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w400,
          fontSize: 11,
        ),
        onTap: (index) {
          switch (index) {
            case 0:
              // Ya estamos en home
              break;
            case 1:
              context.go('/reservas');
              break;
            case 2:
              // Mostrar servicios favoritos o promociones
              _mostrarPromocionesEspeciales();
              break;
            case 3:
              context.go('/profile');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month_outlined),
            activeIcon: Icon(Icons.calendar_month),
            label: 'Citas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_offer_outlined),
            activeIcon: Icon(Icons.local_offer),
            label: 'Ofertas',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  bool _tienesFiltrosActivos(ServicioBusquedaState state) {
    return state.precioMin != null ||
           state.precioMax != null ||
           state.duracionMin != null ||
           state.duracionMax != null;
  }

  void _mostrarFiltros(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => _FiltrosBottomSheet(),
    );
  }

  void _navegarAReserva(Servicio servicio) {
    context.go('/crear-reserva?servicioId=${servicio.id}');
  }

  Future<void> _mostrarDatosPrueba() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    try {
      final datos = await SupabaseService.verificarConexion();
      
      if (mounted) {
        Navigator.pop(context); // Cerrar loading
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Row(
              children: [
                Icon(
                  datos['conexion_exitosa'] ? Icons.check_circle : Icons.error,
                  color: datos['conexion_exitosa'] ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 8),
                Text(datos['conexion_exitosa'] ? 'Conexión Exitosa' : 'Error de Conexión'),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (datos['conexion_exitosa']) ...[
                    _buildInfoRow('Servicios disponibles', '${datos['servicios_disponibles']}'),
                    _buildInfoRow('Usuario autenticado', datos['usuario_autenticado'] ? 'Sí' : 'No'),
                    if (datos['usuario_autenticado']) ...[
                      _buildInfoRow('Nombre usuario', datos['usuario']?['nombre'] ?? 'N/A'),
                      _buildInfoRow('Email usuario', datos['usuario']?['email'] ?? 'N/A'),
                      _buildInfoRow('Citas del usuario', '${datos['citas_usuario']}'),
                    ],
                    const SizedBox(height: 16),
                    const Text('Servicios:', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    ...datos['servicios'].map<Widget>((servicio) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• ${servicio['nombre']} - \$${servicio['precio']}'),
                    )).toList(),
                    if (datos['citas'].isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('Citas:', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...datos['citas'].map<Widget>((cita) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text('• ${cita['servicios']['nombre']} - ${cita['fecha_hora']}'),
                      )).toList(),
                    ],
                  ] else ...[
                    Text('Error: ${datos['error']}'),
                  ],
                  const SizedBox(height: 16),
                  Text('Timestamp: ${datos['timestamp']}', 
                       style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
              if (datos['conexion_exitosa'] && datos['usuario_autenticado'])
                ElevatedButton(
                  onPressed: () => _crearCitaPrueba(),
                  child: const Text('Crear Cita de Prueba'),
                ),
            ],
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Cerrar loading
        
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.error, color: Colors.red),
                SizedBox(width: 8),
                Text('Error'),
              ],
            ),
            content: Text('Error al verificar conexión: $e'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cerrar'),
              ),
            ],
          ),
        );
      }
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Future<void> _crearCitaPrueba() async {
    Navigator.pop(context); // Cerrar diálogo anterior
    
    try {
      // Obtener servicios disponibles
      final servicios = await SupabaseService.getServicios();
      if (servicios.isEmpty) {
        throw Exception('No hay servicios disponibles');
      }
      
      // Crear una cita de prueba con el primer servicio
      final servicio = servicios.first;
      final fechaHora = DateTime.now().add(const Duration(days: 1));
      
      await SupabaseService.crearCita(
        servicioId: servicio['id'],
        fechaHora: fechaHora,
        notas: 'Cita de prueba creada desde la aplicación',
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('¡Cita de prueba creada exitosamente para ${servicio['nombre']}!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error al crear cita de prueba: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildCategoryCard(String title, IconData icon, Color color) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 15),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: InkWell(
          borderRadius: BorderRadius.circular(15),
          onTap: () {
            // Filtrar por categoría
            _searchController.text = title.toLowerCase();
            ref.read(servicioBusquedaProvider.notifier).actualizarQuery(title.toLowerCase());
          },
          child: Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.8),
                  color,
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 30,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getServiceIcon(String serviceName) {
    final name = serviceName.toLowerCase();
    if (name.contains('corte')) return Icons.content_cut;
    if (name.contains('color') || name.contains('tinte')) return Icons.palette;
    if (name.contains('barba')) return Icons.face;
    if (name.contains('cejas')) return Icons.visibility;
    if (name.contains('peinado') || name.contains('estilo')) return Icons.brush;
    if (name.contains('tratamiento') || name.contains('hidrat')) return Icons.spa;
    if (name.contains('maquillaje')) return Icons.face_retouching_natural;
    if (name.contains('manicure') || name.contains('uñas')) return Icons.back_hand;
    if (name.contains('masaje')) return Icons.healing;
    return Icons.content_cut; // Icono por defecto
  }

  Widget _buildModernServiceCard(Servicio servicio) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _navegarAReserva(servicio),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getServiceIcon(servicio.nombre),
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      servicio.nombre,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2D2D2D),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      servicio.descripcion ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          size: 16,
                          color: Colors.grey[500],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${servicio.duracionMinutos} min',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '\$${servicio.precio.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE91E63),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Reservar',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mostrarPromocionesEspeciales() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(25),
            topRight: Radius.circular(25),
          ),
        ),
        child: Column(
          children: [
            // Handle bar
            Container(
              margin: const EdgeInsets.only(top: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE91E63), Color(0xFF9C27B0)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.local_offer,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Ofertas Especiales',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D2D2D),
                    ),
                  ),
                ],
              ),
            ),
            
            // Lista de promociones
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildPromoCard(
                    'Corte + Color',
                    'Corte moderno + coloración completa',
                    85.00,
                    120.00,
                    Icons.content_cut,
                    const Color(0xFFE91E63),
                  ),
                  _buildPromoCard(
                    'Paquete Novias',
                    'Corte + peinado + maquillaje',
                    180.00,
                    250.00,
                    Icons.auto_awesome,
                    const Color(0xFF9C27B0),
                  ),
                  _buildPromoCard(
                    'Tratamiento Completo',
                    'Hidratación + keratina + corte',
                    200.00,
                    280.00,
                    Icons.spa,
                    const Color(0xFF00BCD4),
                  ),
                  _buildPromoCard(
                    'Combo Masculino',
                    'Corte + barba + cejas',
                    45.00,
                    65.00,
                    Icons.man,
                    const Color(0xFF607D8B),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromoCard(String titulo, String descripcion, double precioOferta, 
                        double precioOriginal, IconData icono, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icono,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2D2D2D),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  descripcion,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '\$${precioOferta.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '\$${precioOriginal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 14,
                        decoration: TextDecoration.lineThrough,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Reservar',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FiltrosBottomSheet extends ConsumerStatefulWidget {
  @override
  ConsumerState<_FiltrosBottomSheet> createState() => _FiltrosBottomSheetState();
}

class _FiltrosBottomSheetState extends ConsumerState<_FiltrosBottomSheet> {
  late RangeValues _precioRange;
  late RangeValues _duracionRange;
  
  @override
  void initState() {
    super.initState();
    final state = ref.read(servicioBusquedaProvider);
    _precioRange = RangeValues(
      state.precioMin ?? 0.0,
      state.precioMax ?? 500.0,
    );
    _duracionRange = RangeValues(
      (state.duracionMin ?? 15).toDouble(),
      (state.duracionMax ?? 180).toDouble(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filtros',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              TextButton(
                onPressed: () {
                  ref.read(servicioBusquedaProvider.notifier).limpiarFiltros();
                  Navigator.pop(context);
                },
                child: const Text('Limpiar'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Filtro de precio
          Text(
            'Rango de precio',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          RangeSlider(
            values: _precioRange,
            min: 0,
            max: 500,
            divisions: 50,
            labels: RangeLabels(
              NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(_precioRange.start),
              NumberFormat.currency(symbol: '\$', decimalDigits: 0).format(_precioRange.end),
            ),
            onChanged: (values) {
              setState(() {
                _precioRange = values;
              });
            },
          ),
          
          const SizedBox(height: 24),
          
          // Filtro de duración
          Text(
            'Duración (minutos)',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          RangeSlider(
            values: _duracionRange,
            min: 15,
            max: 180,
            divisions: 11,
            labels: RangeLabels(
              '${_duracionRange.start.round()} min',
              '${_duracionRange.end.round()} min',
            ),
            onChanged: (values) {
              setState(() {
                _duracionRange = values;
              });
            },
          ),
          
          const SizedBox(height: 32),
          
          // Botones
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancelar'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    ref.read(servicioBusquedaProvider.notifier).actualizarFiltrosPrecio(
                      _precioRange.start,
                      _precioRange.end,
                    );
                    ref.read(servicioBusquedaProvider.notifier).actualizarFiltrosDuracion(
                      _duracionRange.start.round(),
                      _duracionRange.end.round(),
                    );
                    Navigator.pop(context);
                  },
                  child: const Text('Aplicar'),
                ),
              ),
            ],
          ),
          
          SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
        ],
      ),
    );
  }


}