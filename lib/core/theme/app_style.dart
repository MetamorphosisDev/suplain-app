import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Suplain Design System Tokens
/// Modern, minimalist, premium, consistent, professional visual direction
/// Zero layout overflow tolerance | Real product images | Accurate payment status
class AppStyle {
  // ===========================================================================
  // COLOR PALETTE
  // ===========================================================================

  /// Primary brand color - Deep teal (#075E54)
  /// Used for primary actions, active states, brand elements
  static const Color primary = Color(0xFF075E54);

  /// Primary hover/pressed state
  static const Color primaryHover = Color(0xFF054D45);

  /// Primary pressed state
  static const Color primaryPressed = Color(0xFF033D36);

  /// Secondary brand color - Medium teal (#0F8B78)
  /// Used for secondary actions, accents, highlights
  static const Color secondary = Color(0xFF0F8B78);

  /// Secondary hover/pressed state
  static const Color secondaryHover = Color(0xFF0C7363);

  /// Mint accent - Light mint (#DDF3EC)
  /// Used for backgrounds, badges, subtle highlights
  static const Color mint = Color(0xFFDDF3EC);

  /// Mint stronger variant for borders
  static const Color mintBorder = Color(0xFFB8E0D5);

  /// App background - Soft off-white (#F7F9F7)
  static const Color background = Color(0xFFF7F9F7);

  /// Surface color - Pure white for cards, sheets
  static const Color surface = Color(0xFFFFFFFF);

  /// Accent/warning - Amber (#F2B544)
  /// Used for warnings, pending states, secondary CTAs
  static const Color accent = Color(0xFFF2B544);

  /// Accent hover
  static const Color accentHover = Color(0xFFE0A33D);

  /// Error/Destructive - Red (#CB4D4D)
  static const Color error = Color(0xFFCB4D4D);

  /// Error hover
  static const Color errorHover = Color(0xFFB33D3D);

  /// Success - Green derived from primary
  static const Color success = Color(0xFF075E54);

  /// Text primary - Dark charcoal (#26332F)
  static const Color textPrimary = Color(0xFF26332F);

  /// Text secondary - Medium gray-green (#64716C)
  static const Color textSecondary = Color(0xFF64716C);

  /// Text tertiary - Lighter gray for hints, placeholders
  static const Color textTertiary = Color(0xFF9AA5A0);

  /// Border/divider color - Light gray-green (#DCE5E0)
  static const Color border = Color(0xFFDCE5E0);

  /// Border focused - Primary color for focus states
  static const Color borderFocus = primary;

  /// Divider color - Slightly lighter than border
  static const Color divider = Color(0xFFE8EDE9);

  /// Overlay scrim for modals, bottom sheets
  static const Color overlay = Color(0xCC000000);

  /// Shadow color
  static const Color shadow = Color(0x1A000000);

  // ===========================================================================
  // SEMANTIC STATUS COLORS (replaces hardcoded colors in status badges)
  // ===========================================================================

  static const Color statusPending = Color(0xFFF2B544); // accent
  static const Color statusConfirmed = Color(0xFF075E54); // primary
  static const Color statusRejected = Color(0xFFCB4D4D); // error
  static const Color statusCompleted = Color(0xFF075E54); // primary/success
  static const Color statusCancelled = Color(0xFF9AA5A0); // textTertiary
  static const Color statusPaid = Color(0xFF075E54); // primary
  static const Color statusAvailable = Color(0xFF075E54); // primary
  static const Color statusLowStock = Color(0xFFF2B544); // accent
  static const Color statusOutOfStock = Color(0xFFCB4D4D); // error

  // Status background colors (10% opacity)
  static const Color statusPendingBg = Color(0x1AFFF2B5); // accent 10%
  static const Color statusConfirmedBg = Color(0x1A075E54); // primary 10%
  static const Color statusRejectedBg = Color(0x1ACB4D4D); // error 10%
  static const Color statusCompletedBg = Color(0x1A075E54); // primary 10%
  static const Color statusCancelledBg = Color(0x1A9AA5A0); // tertiary 10%
  static const Color statusPaidBg = Color(0x1A075E54); // primary 10%
  static const Color statusAvailableBg = Color(0x1A075E54); // primary 10%
  static const Color statusLowStockBg = Color(0x1AFFF2B5); // accent 10%
  static const Color statusOutOfStockBg = Color(0x1ACB4D4D); // error 10%

  // ===========================================================================
  // SPACING SYSTEM (8pt base grid)
  // ===========================================================================

  static const double space0 = 0;
  static const double space1 = 4; // 0.5x
  static const double space2 = 8; // 1x
  static const double space3 = 12; // 1.5x
  static const double space4 = 16; // 2x
  static const double space5 = 20; // 2.5x
  static const double space6 = 24; // 3x
  static const double space7 = 28; // 3.5x
  static const double space8 = 32; // 4x
  static const double space10 = 40; // 5x
  static const double space12 = 48; // 6x
  static const double space16 = 64; // 8x

  // Page/section presets
  static const double pagePadding = space4; // 16
  static const double sectionGap = space6; // 24
  static const double itemGap = space3; // 12
  static const double cardPadding = space4; // 16

  // ===========================================================================
  // BORDER RADIUS SYSTEM
  // ===========================================================================

  static const double radiusNone = 0;
  static const double radiusXs = 4;
  static const double radiusSm = 8;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radius2xl = 24;
  static const double radiusFull = 9999;

  // Semantic radius
  static const double radiusChip = radiusSm; // 8
  static const double radiusButton = radiusMd; // 12
  static const double radiusInput = radiusMd; // 12
  static const double radiusCard = radiusLg; // 16
  static const double radiusSheet = radiusXl; // 20
  static const double radiusAvatar = radiusFull;

  // ===========================================================================
  // SHADOW SYSTEM
  // ===========================================================================

  /// Subtle shadow for cards at rest
  static List<BoxShadow> get shadowSm => [
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
    ),
  ];

  /// Medium shadow for elevated cards, dropdowns
  static List<BoxShadow> get shadowMd => [
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 2),
      blurRadius: 8,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 1),
      blurRadius: 2,
      spreadRadius: 0,
    ),
  ];

  /// Large shadow for modals, bottom sheets
  static List<BoxShadow> get shadowLg => [
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 4),
      blurRadius: 16,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 2),
      blurRadius: 4,
      spreadRadius: 0,
    ),
  ];

  /// XL shadow for overlays, drawers
  static List<BoxShadow> get shadowXl => [
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 8),
      blurRadius: 24,
      spreadRadius: 0,
    ),
    BoxShadow(
      color: shadow,
      offset: const Offset(0, 4),
      blurRadius: 8,
      spreadRadius: 0,
    ),
  ];

  // ===========================================================================
  // TYPOGRAPHY SYSTEM
  // Fonts: Plus Jakarta Sans (headings), Inter (body)
  // ===========================================================================

  // --- Display / Hero ---
  static final TextStyle displayLarge = GoogleFonts.plusJakartaSans(
    fontSize: 32,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    height: 1.2,
    letterSpacing: -0.5,
  );

  static final TextStyle displayMedium = GoogleFonts.plusJakartaSans(
    fontSize: 28,
    fontWeight: FontWeight.w800,
    color: textPrimary,
    height: 1.2,
    letterSpacing: -0.4,
  );

  static final TextStyle displaySmall = GoogleFonts.plusJakartaSans(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.25,
    letterSpacing: -0.3,
  );

  // --- Headings ---
  static final TextStyle headingLg = GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.3,
    letterSpacing: -0.3,
  );

  static final TextStyle headingMd = GoogleFonts.plusJakartaSans(
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.3,
    letterSpacing: -0.2,
  );

  static final TextStyle headingSm = GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.35,
    letterSpacing: -0.2,
  );

  static final TextStyle headingXs = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    height: 1.4,
  );

  // --- Title (section headers) ---
  static final TextStyle titleLg = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );

  static final TextStyle titleMd = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );

  static final TextStyle titleSm = GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    height: 1.4,
  );

  // --- Body ---
  static final TextStyle bodyLg = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static final TextStyle bodyMd = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static final TextStyle bodySm = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  static final TextStyle bodyXs = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    height: 1.5,
  );

  // --- Body Emphasis (medium weight) ---
  static final TextStyle bodyLgEmphasis = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 1.5,
  );

  static final TextStyle bodyMdEmphasis = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 1.5,
  );

  static final TextStyle bodySmEmphasis = GoogleFonts.inter(
    fontSize: 13,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    height: 1.5,
  );

  // --- Caption / Label ---
  static final TextStyle captionLg = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.4,
  );

  static final TextStyle captionMd = GoogleFonts.inter(
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.4,
  );

  static final TextStyle captionSm = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    height: 1.4,
  );

  // --- Overline / Badge ---
  static final TextStyle overline = GoogleFonts.inter(
    fontSize: 10,
    fontWeight: FontWeight.w600,
    color: textSecondary,
    height: 1.4,
    letterSpacing: 0.5,
  );

  // --- Button Labels ---
  static final TextStyle buttonLg = GoogleFonts.plusJakartaSans(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.3,
  );

  static final TextStyle buttonMd = GoogleFonts.plusJakartaSans(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.3,
  );

  static final TextStyle buttonSm = GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    height: 1.3,
  );

  // ===========================================================================
  // SEMANTIC TYPOGRAPHY ALIASES (for backward compatibility & clarity)
  // ===========================================================================

  static final TextStyle heading = headingLg;
  static final TextStyle title = headingSm;
  static final TextStyle body = bodyMd;
  static final TextStyle caption = captionMd;

  // ===========================================================================
  // COMPONENT SIZING
  // ===========================================================================

  /// Standard button heights
  static const double buttonHeightLg = 56;
  static const double buttonHeightMd = 48;
  static const double buttonHeightSm = 40;
  static const double buttonHeightXs = 36;

  /// Standard icon sizes
  static const double iconXs = 12;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 28;
  static const double icon2xl = 32;

  /// Avatar sizes
  static const double avatarXs = 24;
  static const double avatarSm = 32;
  static const double avatarMd = 40;
  static const double avatarLg = 48;
  static const double avatarXl = 56;
  static const double avatar2xl = 72;
  static const double avatar3xl = 88;

  /// Product image aspect ratio (width / height)
  static const double productImageAspectRatio = 0.68;

  /// Input field heights
  static const double inputHeightLg = 56;
  static const double inputHeightMd = 48;
  static const double inputHeightSm = 40;

  /// Bottom nav bar height
  static const double bottomNavHeight = 72;

  /// App bar height
  static const double appBarHeight = 56;

  // ===========================================================================
  // SEMANTIC ALIASES (for backward compatibility)
  // ===========================================================================

  static const Color white = surface;

  // ===========================================================================
  // ANIMATION DURATIONS
  // ===========================================================================

  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 250);
  static const Duration durationSlow = Duration(milliseconds: 350);
  static const Duration durationSlowest = Duration(milliseconds: 500);

  static const Curve curveStandard = Curves.easeInOut;
  static const Curve curveEmphasized = Curves.easeOutCubic;
  static const Curve curveDecelerate = Curves.decelerate;

  // ===========================================================================
  // HELPER METHODS
  // ===========================================================================

  /// Get status color by status string
  static Color getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return statusPending;
      case 'confirmed':
        return statusConfirmed;
      case 'rejected':
        return statusRejected;
      case 'completed':
        return statusCompleted;
      case 'cancelled':
        return statusCancelled;
      case 'paid':
        return statusPaid;
      case 'available':
        return statusAvailable;
      case 'low_stock':
        return statusLowStock;
      case 'out_of_stock':
        return statusOutOfStock;
      default:
        return textSecondary;
    }
  }

  /// Get status background color by status string
  static Color getStatusBgColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return statusPendingBg;
      case 'confirmed':
        return statusConfirmedBg;
      case 'rejected':
        return statusRejectedBg;
      case 'completed':
        return statusCompletedBg;
      case 'cancelled':
        return statusCancelledBg;
      case 'paid':
        return statusPaidBg;
      case 'available':
        return statusAvailableBg;
      case 'low_stock':
        return statusLowStockBg;
      case 'out_of_stock':
        return statusOutOfStockBg;
      default:
        return divider;
    }
  }

  /// Get status label in Indonesian
  static String getStatusLabel(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return 'Menunggu';
      case 'confirmed':
        return 'Dikonfirmasi';
      case 'rejected':
        return 'Ditolak';
      case 'completed':
        return 'Selesai';
      case 'cancelled':
        return 'Dibatalkan';
      case 'paid':
        return 'Lunas';
      case 'available':
        return 'Tersedia';
      case 'low_stock':
        return 'Stok Menipis';
      case 'out_of_stock':
        return 'Stok Habis';
      default:
        return status ?? '-';
    }
  }
}