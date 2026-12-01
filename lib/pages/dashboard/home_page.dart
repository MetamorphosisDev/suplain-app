import 'package:flutter/material.dart';

import '../../components/dashboard_shell.dart';

/// Thin wrapper that mounts the shared [DashboardShell].
///
/// The shell owns the navigation menu, app bar, scaffold, and the
/// active tab state. This class exists only so the `/home` route
/// still resolves to the dashboard experience without duplicating the
/// shell's layout.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const DashboardShell();
  }
}
