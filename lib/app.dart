import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SuplainApp extends StatelessWidget {
  final GoRouter router;

  const SuplainApp({super.key, required this.router});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Suplain',
      routerConfig: router,
    );
  }
}
