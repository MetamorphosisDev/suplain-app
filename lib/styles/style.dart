import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppStyle {
  // colors
  static const Color primary = Color(0xFF075E54);
  static const Color secondary = Color(0xFF0F8B78);
  static const Color mint = Color(0xFFDDF3EC);
  static const Color background = Color(0xFFF7F9F7);
  static const Color accent = Color(0xFFF2B544);

  // text colors
  static const Color textPrimary = Color(0xFF26332F);
  static const Color textSecondary = Color(0xFF64716C);

  // other colors
  static const Color border = Color(0xFFDCE5E0);
  static const Color white = Color(0xFFFFFFFF);
  static const Color error = Color(0xFFCB4D4D);

  // text styles
  static TextStyle heading = GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: textPrimary,
  );

  static TextStyle title = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );

  static TextStyle body = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textPrimary,
  );

  static TextStyle caption = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textSecondary,
  );
}
