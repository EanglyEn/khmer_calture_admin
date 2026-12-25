import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../auth/auth_controller.dart';
import '../dashboard/dashboard_page.dart';
import '../items/items_page.dart';
import '../records/records_page.dart';

enum AdminSection {
  dashboard('Dashboard', Icons.dashboard_outlined, Icons.dashboard),
  items('Items', Icons.temple_buddhist_outlined, Icons.temple_buddhist),
  records('Records', Icons.article_outlined, Icons.article);

  const AdminSection(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({super.key});

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  AdminSection _section = AdminSection.dashboard;

  void _open(AdminSection section) => setState(() => _section = section);

  @override
  Widget build(BuildContext context) {
    final page = switch (_section) {
      AdminSection.dashboard => DashboardPage(
          onOpenItems: () => _open(AdminSection.items),
          onOpenRecords: () => _open(AdminSection.records),
        ),
      AdminSection.items => const ItemsPage(),
      AdminSection.records => const RecordsPage(),
    };
    return Scaffold(
      body: Row(children: [
        NavigationRail(
          extended: MediaQuery.sizeOf(context).width >= 1100,
          selectedIndex: _section.index,
          onDestinationSelected: (i) => _open(AdminSection.values[i]),
          leading: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Icon(Icons.admin_panel_settings, color: Theme.of(context).colorScheme.primary, size: 32),
          ),
          trailing: Expanded(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: IconButton(
                  tooltip: 'Sign out ${ref.watch(authControllerProvider).email ?? ''}'.trim(),
                  icon: const Icon(Icons.logout),
                  onPressed: () => ref.read(authControllerProvider.notifier).signOut(),
                ),
              ),
            ),
          ),
          destinations: [
            for (final s in AdminSection.values)
              NavigationRailDestination(icon: Icon(s.icon), selectedIcon: Icon(s.selectedIcon), label: Text(s.label)),
          ],
        ),
        const VerticalDivider(width: 1),
        Expanded(child: page),
      ]),
    );
  }
}
