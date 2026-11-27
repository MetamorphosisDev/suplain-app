import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';
import '../../components/app_bar.dart';
import '../../components/home_page/welcome_cart.dart';
// import '../../components/home_page/services/category_section.dart';
import '../../components/home_page/services/product_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? token;
  // String? selectedCategoryId;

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
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      return;
    }

    setState(() {
      token = savedToken;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (token == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppStyle.background,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(56),
        child: Appbar(),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome
            Text('Welcome!', style: AppStyle.heading),
            const SizedBox(height: 8),
            Text(
              'Find raw materials and manage your business needs more easily.',
              style: AppStyle.caption,
            ),
            const SizedBox(height: 28),

            const WelcomeCard(),

            const SizedBox(height: 28),

            // Categories
            Text('Categories', style: AppStyle.title),
            const SizedBox(height: 16),
            // CategorySection(
            //   onCategorySelected: (categoryId) {
            //     setState(() {
            //       selectedCategoryId = categoryId;
            //     });
            //   },
            // ),

            const SizedBox(height: 28),

            // Products
            Text('New', style: AppStyle.title),
            const SizedBox(height: 16),
            // ProductSection(categoryId: selectedCategoryId),
            ProductSection(),
          ],
        ),
      ),
    );
  }
}
