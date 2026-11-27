import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../styles/style.dart';
import 'login_page.dart';
import 'register_page.dart';

class WelcomeScreenPage extends StatelessWidget {
  const WelcomeScreenPage({super.key});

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
                    const TextSpan(text: 'Your '),
                    TextSpan(
                      text: 'Business',
                      style: TextStyle(
                        color: AppStyle.secondary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const TextSpan(text: ' Supplies,'),
                    const TextSpan(text: '\nMade for '),
                    TextSpan(
                      text: 'Easier.',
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

              // Animation
              Expanded(
                flex: 5,
                child: ClipRect(
                  child: Transform.scale(
                    scale: 1.4,
                    child: Lottie.asset(
                      'assets/animations/truck.json',
                      width: double.infinity,
                      height: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),

              // Heading
              Column(
                children: [
                  Text(
                    'Welcome to',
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
                    'Suplain.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 76,
                      fontWeight: FontWeight.w800,
                      color: AppStyle.textPrimary,
                      letterSpacing: -1.8,
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Description
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  'Get your business supplies easily, quickly, and conveniently.',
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

              // Login Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppStyle.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Sign In',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Register Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterPage()),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    backgroundColor: AppStyle.accent,
                    foregroundColor: AppStyle.textPrimary,
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Text(
                    'Create Account',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Footer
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
