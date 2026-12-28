import 'package:material_ui/material_ui.dart';

/// Brand and semantic color tokens for supplyshare.
///
/// Primary palette: Navy Blue, Light Blue, and White.
abstract final class AppColors {
  // Core brand colors
  static const Color navy = Color(0xFF0B2545);
  static const Color navyMedium = Color(0xFF133B6B);
  static const Color navyDark = Color(0xFF071A30);
  static const Color lightBlue = Color(0xFF38A3E8);
  static const Color skyBlue = Color(0xFF72C8FF);
  static const Color iceBlue = Color(0xFFE6F4FD);
  static const Color iceBlueStrong = Color(0xFFCDE9FB);
  static const Color white = Color(0xFFFFFFFF);

  // Light surfaces & neutrals
  static const Color backgroundLight = Color(0xFFF4F8FC);
  static const Color surfaceVariantLight = Color(0xFFEBF2F9);
  static const Color borderLight = Color(0xFFD6E4F0);
  static const Color textPrimaryLight = Color(0xFF0D223D);
  static const Color textSecondaryLight = Color(0xFF4F647D);

  // Dark surfaces & neutrals
  static const Color backgroundDark = Color(0xFF071A30);
  static const Color surfaceDark = Color(0xFF0F2B4D);
  static const Color surfaceVariantDark = Color(0xFF173A63);
  static const Color borderDark = Color(0xFF234B7A);
  static const Color textPrimaryDark = Color(0xFFF1F7FD);
  static const Color textSecondaryDark = Color(0xFFAFC6DE);

  // Semantic accents
  static const Color success = Color(0xFF1B8A5A);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFC62828);

  // Hero gradient
  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy, navyMedium, Color(0xFF1D6FA5)],
  );

  static const LinearGradient heroGradientDark = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF10325C), Color(0xFF184D82), Color(0xFF1E6FA6)],
  );
}
