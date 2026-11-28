import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';
import '../../components/app_bar.dart';
import '../../components/navigation_menu.dart';
import '../../components/dashboard_skeleton.dart';
import '../../components/_pages/home_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? token;

  // Navigation
  int selectedIndex = 2;

  void onNavigationTap(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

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
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
      return;
    }

    setState(() {
      token = savedToken;
    });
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
