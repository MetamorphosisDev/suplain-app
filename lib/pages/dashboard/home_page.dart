import 'package:flutter/material.dart';

import '../../styles/style.dart';
import '../../utils/token_storage.dart';
import '../../components/app_bar.dart';
import '../../components/home_page/menu_card.dart';
import '../../components/home_page/welcome_cart.dart';
import '../../components/home_page/product_section.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? token;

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
            Text('Selamat Datang!', style: AppStyle.heading),

            const SizedBox(height: 8),

            Text(
              'Temukan bahan baku dan kelola kebutuhan UMKM kamu dengan lebih mudah.',
              style: AppStyle.caption,
            ),

            const SizedBox(height: 28),

            const WelcomeCard(),

            const SizedBox(height: 28),

            // Menu
            Text('Mulai Sekarang', style: AppStyle.heading),

            const SizedBox(height: 16),

            Row(
              children: [
                const Expanded(
                  child: MenuCard(
                    icon: Icons.inventory_2_outlined,
                    title: 'Produk',
                    subtitle: 'Cari bahan baku',
                  ),
                ),

                const SizedBox(width: 16),

                const Expanded(
                  child: MenuCard(
                    icon: Icons.shopping_bag_outlined,
                    title: 'Pesanan',
                    subtitle: 'Lihat pesanan',
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            ProductSection(),
          ],
        ),
      ),
    );
  }
}
