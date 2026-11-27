import 'package:flutter/material.dart';

import 'api/client/api_client.dart';
import 'routes/app_routes.dart';
import 'pages/auth/welcome_page.dart';
import 'pages/dashboard/home_page.dart';

class SuplainApp extends StatelessWidget {
  const SuplainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Suplain',
      routes: AppRoutes.routes,
      home: FutureBuilder<String?>(
        future: APIClient.getToken(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          if (snapshot.hasError) {
            return const WelcomeScreenPage();
          }

          final token = snapshot.data;

          if (token != null && token.isNotEmpty) {
            return const HomePage();
          }

          return const WelcomeScreenPage();
        },
      ),
    );
  }
}
