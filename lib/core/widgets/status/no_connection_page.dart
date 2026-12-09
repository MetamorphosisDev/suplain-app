import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:suplain_application/core/theme/app_style.dart';

import 'package:suplain_application/api/client/api_client.dart';

class NoConnectionPage extends StatefulWidget {
  const NoConnectionPage({super.key});

  @override
  State<NoConnectionPage> createState() => _NoConnectionPageState();
}

class _NoConnectionPageState extends State<NoConnectionPage> {
  bool _isLoading = false;

  Future<void> _retryConnection() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    final isConnected = await APIClient.checkConnection();

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (isConnected) {
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppStyle.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
          child: Column(
            children: [
              const SizedBox(height: 8),

              Text.rich(
                TextSpan(
                  children: [
                    const TextSpan(text: 'Stay '),
                    TextSpan(
                      text: 'Connected',
                      style: TextStyle(
                        color: AppStyle.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const TextSpan(text: ','),
                    const TextSpan(text: '\nKeep Your Business '),
                    TextSpan(
                      text: 'Moving.',
                      style: TextStyle(
                        color: AppStyle.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppStyle.textPrimary,
                  height: 1.5,
                  letterSpacing: -0.5,
                ),
              ),

              Expanded(
                flex: 5,
                child: ClipRect(
                  child: Transform.scale(
                    scale: 1.3,
                    child: Lottie.asset(
                      'assets/animations/no_connection.json',
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              Column(
                children: [
                  Text(
                    'Oops!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 25,
                      fontWeight: FontWeight.w500,
                      color: AppStyle.textPrimary.withValues(alpha: 0.75),
                      letterSpacing: -0.8,
                      height: 1.3,
                    ),
                  ),
                  Text(
                    'No Connection.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      color: AppStyle.textPrimary,
                      letterSpacing: -1.8,
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'It looks like your internet connection is unavailable. '
                  'Please check your connection and try again.',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppStyle.textPrimary.withValues(alpha: 0.7),
                    height: 1.7,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _retryConnection,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.primary,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppStyle.primary.withValues(
                      alpha: 0.6,
                    ),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          "Try Again",
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () => context.pop(),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppStyle.accent,
                    foregroundColor: AppStyle.textPrimary,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    "Go Back",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(
                '© 2026 Suplain. All rights reserved.',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  color: AppStyle.textPrimary.withValues(alpha: 0.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
