import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/reservas/reservas_screen.dart';
import '../screens/reservas/crear_reserva_screen.dart';
import '../screens/splash/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);
  
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final isLoading = authState.isLoading;
      final isAuthenticated = authState.user != null;
      final isOnSplash = state.uri.path == '/splash';
      final isOnAuth = state.uri.path == '/login' || state.uri.path == '/register';

      // Si está cargando, mantener en splash
      if (isLoading && !isOnSplash) {
        return '/splash';
      }

      // Si no está autenticado y no está en páginas de auth, ir a login
      if (!isAuthenticated && !isOnAuth && !isOnSplash) {
        return '/login';
      }

      // Si está autenticado y está en páginas de auth o splash, ir a home
      if (isAuthenticated && (isOnAuth || isOnSplash)) {
        return '/home';
      }

      // Permitir que el SplashScreen maneje su propia navegación
      // No redirigir automáticamente desde splash

      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/home',
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/reservas',
        name: 'reservas',
        builder: (context, state) => const ReservasScreen(),
      ),
      GoRoute(
        path: '/crear-reserva',
        name: 'crear-reserva',
        builder: (context, state) {
          final servicioId = state.uri.queryParameters['servicioId'];
          return CrearReservaScreen(servicioId: servicioId);
        },
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              'Página no encontrada',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'La página que buscas no existe.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/home'),
              child: const Text('Ir al inicio'),
            ),
          ],
        ),
      ),
    ),
  );
});