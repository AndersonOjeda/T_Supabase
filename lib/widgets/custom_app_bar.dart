import 'package:flutter/material.dart';
import '../models/usuario.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Usuario? usuario;
  final VoidCallback? onProfileTap;
  final VoidCallback? onLogoutTap;

  const CustomAppBar({
    super.key,
    required this.title,
    this.usuario,
    this.onProfileTap,
    this.onLogoutTap,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.primary,
      foregroundColor: Colors.white,
      actions: [
        if (usuario != null) ...[
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'profile':
                  onProfileTap?.call();
                  break;
                case 'logout':
                  onLogoutTap?.call();
                  break;
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'profile',
                child: Row(
                  children: [
                    const Icon(Icons.person),
                    const SizedBox(width: 8),
                    Text('Perfil'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, color: Colors.red),
                    const SizedBox(width: 8),
                    Text(
                      'Cerrar sesión',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.white,
                    child: usuario?.avatar != null
                        ? ClipOval(
                            child: Image.network(
                              usuario!.avatar!,
                              width: 32,
                              height: 32,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Icon(
                                  Icons.person,
                                  color: Theme.of(context).colorScheme.primary,
                                );
                              },
                            ),
                          )
                        : Icon(
                            Icons.person,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _obtenerNombreCorto(usuario?.nombre ?? 'Usuario'),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(
                    Icons.arrow_drop_down,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),
        ] else ...[
          IconButton(
            onPressed: onProfileTap,
            icon: const Icon(Icons.person),
          ),
        ],
      ],
    );
  }

  String _obtenerNombreCorto(String nombre) {
    final palabras = nombre.trim().split(' ');
    if (palabras.isEmpty) return 'Usuario';
    if (palabras.length == 1) return palabras[0];
    return '${palabras[0]} ${palabras[1][0]}.';
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}