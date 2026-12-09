import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'package:suplain_application/core/theme/app_style.dart';
import 'package:suplain_application/core/utils/api_helpers.dart';
import 'package:suplain_application/core/widgets/buttons/app_button.dart';
import 'package:suplain_application/core/widgets/status/state_views.dart';
import 'package:suplain_application/core/widgets/feedback/toast_notification.dart';
import 'package:suplain_application/api/services/payment_service.dart';

class PaymentProcessingPage extends StatefulWidget {
  final String orderId;
  final int orderAmount;
  final String redirectUrl;

  const PaymentProcessingPage({
    super.key,
    required this.orderId,
    required this.orderAmount,
    required this.redirectUrl,
  });

  @override
  State<PaymentProcessingPage> createState() => _PaymentProcessingPageState();
}

class _PaymentProcessingPageState extends State<PaymentProcessingPage> {
  late final WebViewController _webViewController;
  bool _isLoadingWebView = true;
  String? _errorMessage;
  Timer? _pollTimer;
  bool _isPolling = false;
  bool _isLeaving = false;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
    _loadPaymentPage();
    _startPolling();
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  void _initializeWebView() {
    _webViewController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (!mounted) return;
            setState(() => _isLoadingWebView = true);
          },
          onPageFinished: (String url) {
            if (!mounted) return;
            setState(() => _isLoadingWebView = false);
          },
          onNavigationRequest: (NavigationRequest request) {
            return _handleNavigationRequest(request);
          },
          onWebResourceError: (WebResourceError error) {
            if (!mounted) return;
            if (error.description.contains('net::ERR_')) {
              setState(() {
                _errorMessage = 'Koneksi ke halaman pembayaran gagal. Periksa internet Anda.';
              });
            }
          },
        ),
      );
  }

  Future<void> _loadPaymentPage() async {
    try {
      _webViewController.loadRequest(Uri.parse(widget.redirectUrl));
      setState(() => _errorMessage = null);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = friendlyErrorMessage(e);
      });
    }
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    return NavigationDecision.navigate;
  }

  void _startPolling() {
    _pollTimer = Timer.periodic(const Duration(seconds: 8), (_) {
      if (mounted && !_isPolling) {
        _checkPaymentStatus(autoNavigate: true);
      }
    });
  }

  Future<void> _checkPaymentStatus({bool autoNavigate = false}) async {
    if (_isPolling) return;
    _isPolling = true;

    try {
      final response = await PaymentService.checkPaymentStatus(widget.orderId);
      if (!mounted) return;

      dynamic data;
      if (response is Map && response['data'] is Map) {
        data = response['data'];
      } else if (response is Map) {
        data = response;
      }

      if (data == null) {
        throw Exception('Data pembayaran tidak ditemukan.');
      }

      final paymentStatus = data['payment_status']?.toString() ?? 'pending';

      // Auto-navigate only if status is terminal and we're in auto-poll mode
      if (autoNavigate &&
          (paymentStatus == 'paid' ||
              paymentStatus == 'rejected' ||
              paymentStatus == 'expired')) {
        _pollTimer?.cancel();
        if (mounted) {
          _navigateToStatusPage(paymentStatus, data);
        }
      } else if (!autoNavigate) {
        // Manual check - always navigate to status page
        if (mounted) {
          _navigateToStatusPage(paymentStatus, data);
        }
      }
    } catch (e) {
      if (!mounted) return;
      if (!autoNavigate) {
        CustomToast.show(
          context,
          message: friendlyErrorMessage(e),
          icon: Icons.error_outline,
          color: AppStyle.error,
        );
      }
    } finally {
      if (mounted) {
        _isPolling = false;
      }
    }
  }

  void _navigateToStatusPage(String status, Map<String, dynamic> paymentData) {
    context.go(
      '/payments/${widget.orderId}/status',
      extra: {
        'orderId': widget.orderId,
        'orderAmount': widget.orderAmount,
        'paymentStatus': status,
        'paymentData': paymentData,
      },
    );
  }

  Future<void> _onBackPressed() async {
    if (_isLeaving) return;
    _isLeaving = true;
    // Reconcile once before leaving; if Midtrans has no transaction yet, the backend keeps it pending.
    try {
      await PaymentService.checkPaymentStatus(widget.orderId);
    } catch (_) {
      // Leaving the hosted checkout must remain possible during network errors.
    }
    if (!mounted) return;
    _pollTimer?.cancel();
    context.go('/orders/${widget.orderId}');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBackPressed();
      },
      child: Scaffold(
        backgroundColor: AppStyle.background,
        appBar: AppBar(
          toolbarHeight: 56,
          backgroundColor: AppStyle.background,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          titleSpacing: 24,
          leading: IconButton(
            onPressed: () => _onBackPressed(),
            icon: const Icon(Icons.arrow_back),
          ),
          title: Text('Proses Pembayaran', style: AppStyle.title),
        ),
        body: SafeArea(
          child: _errorMessage != null
              ? ErrorState(
                  title: 'Gagal Memuat Halaman Pembayaran',
                  message: _errorMessage!,
                  actionLabel: "Try Again",
                  onAction: _loadPaymentPage,
                )
              : Stack(
                  children: [
                    WebViewWidget(controller: _webViewController),
                    if (_isLoadingWebView)
                      Container(
                        color: AppStyle.overlay,
                        child: const Center(
                          child: LoadingState(
                            message: 'Memuat halaman pembayaran...',
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        bottomNavigationBar: !_isLoadingWebView
            ? SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(AppStyle.pagePadding),
                  child: AppButtonBuilder(
                    button: AppButtonBuilder.primary(
                      label: 'Periksa Status Sekarang',
                      onPressed: () => _checkPaymentStatus(autoNavigate: false),
                      size: AppButtonSize.lg,
                      isLoading: _isPolling,
                      icon: Icons.refresh_rounded,
                      iconTrailing: true,
                    ),
                  ),
                ),
              )
            : null,
      ),
    );
  }
}
