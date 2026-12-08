import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/routing/app_routes.dart';
import 'core/utils/connection_handler.dart';
import 'api/client/api_client.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final token = await APIClient.getToken();

  final initialLocation = (token != null && token.isNotEmpty)
      ? AppRoutes.home
      : AppRoutes.welcome;

  final router = buildAppRouter(initialLocation: initialLocation);

  ConnectionHandler.initialize(router);

  runApp(SuplainApp(router: router));
}
