import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/client/api_client.dart';
import 'routes/app_routes.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  // Determine the initial route based on whether a token is stored.
  // This preserves the original app.dart FutureBuilder behaviour:
  // users with a valid token go straight to the dashboard,
  // everyone else starts at the welcome screen.
  final token = await APIClient.getToken();
  final initialLocation = (token != null && token.isNotEmpty)
      ? AppRoutes.home
      : AppRoutes.welcome;

  final router = buildAppRouter(initialLocation: initialLocation);

  runApp(SuplainApp(router: router));
}
