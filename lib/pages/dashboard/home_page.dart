import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';

import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';
import '../../components/_pages/home_page.dart';

import '../../routes/app_routes.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? token;

  // Navigation
  int selectedIndex = 2;

  @override
  void initState() {
    super.initState();
    checkToken();
  }

  // Check token
  Future<void> checkToken() async {
    final savedToken = await TokenStorage.getToken();

    if (!mounted) return;

    if (savedToken == null || savedToken.isEmpty) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.welcome,
        (route) => false,
      );
      return;
    }

    setState(() {
      token = savedToken;
    });
  }

  // Navigation
  void onNavigationTap(int index) {
    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, AppRoutes.products);
        break;

      case 1:
        setState(() {
          selectedIndex = 2;
        });
        break;

      case 2:
        setState(() {
          selectedIndex = 2;
        });
        break;

      case 3:
        // Notifications
        Navigator.pushReplacementNamed(context, AppRoutes.notifications);
        break;

      case 4:
        setState(() {
          selectedIndex = 2;
        });
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return const Scaffold(body: DashboardHomeSkeleton());
    }

    return Scaffold(
      backgroundColor: AppStyle.background,

      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(),
      ),

      body: const SafeArea(child: HomeContent()),

      bottomNavigationBar: SafeArea(
        child: NavigationMenu(index: selectedIndex, onTap: onNavigationTap),
      ),
    );
  }
}
