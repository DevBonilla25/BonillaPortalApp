import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bonilla_portal/core/utils/my_colors.dart';
import 'package:bonilla_portal/features/logistics/presentation/logistics_providers.dart';

class LogisticsHomePage extends ConsumerWidget {
  const LogisticsHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(logisticsSessionUserProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Logistica')),
      body: userAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (user) {
          final role = user.rol ?? '';
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Hola, ${user.nombres ?? user.userName ?? ''}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: MyColors.secondyColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                role.isEmpty ? 'Rol no definido' : role,
                style: TextStyle(color: MyColors.secondyColorOpacity),
              ),
              const SizedBox(height: 20),
              _ActionTile(
                icon: Icons.route_outlined,
                title: 'Rutas de reparto',
                subtitle: 'Consulta tu ruta, orden de entregas y novedades.',
                onTap: () => Navigator.pushNamed(context, 'logistics/routes'),
              ),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.assignment_outlined,
                title: 'Tickets activos',
                subtitle: 'Consulta entregas pendientes, en ruta y novedades.',
                onTap: () => Navigator.pushNamed(context, 'logistics/tickets'),
              ),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.history_outlined,
                title: 'Historial de entregas',
                subtitle: 'Consulta tickets entregados y cerrados.',
                onTap: () =>
                    Navigator.pushNamed(context, 'logistics/tickets/history'),
              ),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.notifications_none_outlined,
                title: 'Notificaciones',
                subtitle: 'Historial de asignaciones y despachos.',
                onTap: () =>
                    Navigator.pushNamed(context, 'logistics/notifications'),
              ),
              const SizedBox(height: 12),
              _ActionTile(
                icon: Icons.sync_outlined,
                title: 'Sincronizacion',
                subtitle: 'Base preparada para eventos offline pendientes.',
                onTap: null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ActionTile extends StatelessWidget {
  const _ActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border.all(color: MyColors.outline),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            children: [
              Icon(icon, color: MyColors.primarycolorDark),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: MyColors.secondyColorOpacity,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null) const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
