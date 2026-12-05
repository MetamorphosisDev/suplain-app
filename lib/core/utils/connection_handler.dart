import 'package:go_router/go_router.dart';

class ConnectionHandler {
  ConnectionHandler._();

  static GoRouter? _router;
  static bool _isShowing = false;

  static void initialize(GoRouter router) {
    _router = router;
  }

  static void show() {
    if (_isShowing || _router == null) return;

    _isShowing = true;

    _router!.push('/no-connection').then((_) {
      _isShowing = false;
    });
  }

  static void close() {
    if (!_isShowing || _router == null) return;

    _router!.pop();
    _isShowing = false;
  }
}
