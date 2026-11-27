import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppStyle {
  // Colors
  static const Color primary = Color(0xFF075E54);
  static const Color secondary = Color(0xFF0F8B78);
  static const Color mint = Color(0xFFDDF3EC);
  static const Color background = Color(0xFFF7F9F7);
  static const Color accent = Color(0xFFF2B544);

  // Text colors
  static const Color textPrimary = Color(0xFF26332F);
  static const Color textSecondary = Color(0xFF64716C);

  // Other colors
  static const Color border = Color(0xFFDCE5E0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFCB4D4D);

  // Text styles

  // Page heading
  static final TextStyle heading = GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.3,
  );

  // Section title
  static final TextStyle title = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.4,
  );

  // Regular content
  static final TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  // Supporting information
  static final TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    height: 1.4,
  );
}
