import 'package:flutter/material.dart';

/// Central color registry for the Atirath Trading application.
/// All UI colors are declared here to ensure visual consistency and single-source theming.
class AppColors {
  AppColors._();

  // ==========================================
  // BRAND PRIMARY & ACCENT COLORS
  // ==========================================
  static const Color primaryBlue = Color(0xFF0049B7);
  static const Color darkBlue = Color(0xFF0B2147);
  static const Color navyText = Color(0xFF0C2340);
  static const Color primaryRed = Color(0xFFE52828);
  static const Color logoRed = Color(0xFFD80000);

  static const Color blueAccent = Color(0xFF0056D2);
  static const Color blueVibrant = Color(0xFF0066FF);
  static const Color blueRoyal = Color(0xFF00388A);
  static const Color blueDeep = Color(0xFF0040A8);
  static const Color blueLight = Color(0xFF0D6EFD);
  static const Color blueWave = Color(0xFF388BFF);
  static const Color navyDark = Color(0xFF002B66);
  static const Color navyBase = Color(0xFF0A2346);
  static const Color navyDeepest = Color(0xFF06152B);
  static const Color navySurface = Color(0xFF0D254C);
  static const Color navyLink = Color(0xFF335C9A);

  /// Signature gradient matching the "GROUP" branding in the logo
  static const LinearGradient logoGroupGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      Color(0xFF0066FF), // vibrant brand blue
      Color(0xFF0049B7), // signature primary blue
      Color(0xFF002B66), // deep royal navy blue
    ],
  );

  // Red Accents
  static const Color redCrimson = Color(0xFFC81010);
  static const Color redDark = Color(0xFFB91C1C);
  static const Color redMuted = Color(0xFFF87171);
  static const Color redBorderLight = Color(0xFFFCA5A5);
  static const Color redBorderSubtle = Color(0xFFFECACA);
  static const Color redSoftBorder = Color(0xFFFED0D5);
  static const Color redWarningBg = Color(0xFFFEE2E2);
  static const Color redLightSurface = Color(0xFFFEF2F2);
  static const Color redAlertSurface = Color(0xFFFFF5F5);

  // ==========================================
  // BACKGROUNDS & SURFACES
  // ==========================================
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFFFFFFF);
  static const Color cardBg = Color(0xFFFFFFFF);
  static const Color surface = Color(0xFFF8FAFC);
  static const Color scaffoldAlt = Color(0xFFF7F9FC);
  static const Color scaffoldBg = Color(0xFFF7FAFD);
  static const Color scaffoldLight = Color(0xFFF8FAFD);
  static const Color offWhiteSurface = Color(0xFFF9FBFE);
  static const Color softBlueBg = Color(0xFFF1F5FB);
  static const Color inputBg = Color(0xFFFBFDFF);
  static const Color inputFieldBg = Color(0xFFF3F6FA);
  static const Color bannerBg = Color(0xFFF0F6FF);
  static const Color tabInactiveBg = Color(0xFFF4F6F9);
  static const Color grayLightBg = Color(0xFFF1F5F9);
  static const Color graySoftBg = Color(0xFFF1F4F9);
  static const Color neutralLightBg = Color(0xFFF1F5FA);
  static const Color neutralBackground = Color(0xFFEFF3F8);
  static const Color graySurface = Color(0xFFEFF4FA);
  static const Color graySubtle = Color(0xFFE4ECF4);
  static const Color iceWhiteBg = Color(0xFFF4F8FD);

  // Blue Tints & Backgrounds
  static const Color blueSoftBg = Color(0xFFE8F2FF);
  static const Color blueLightCardBg = Color(0xFFEBF3FC);
  static const Color blueSubtleSurface = Color(0xFFEDF5FD);
  static const Color bluePillBg = Color(0xFFEEF5FF);
  static const Color metricCardBgBlue = Color(0xFFEFF5FD);
  static const Color profileBlueTint = Color(0xFFEFF7FF);
  static const Color blueIceBg = Color(0xFFE0EDFE);
  static const Color blueIceTint = Color(0xFFE0EFFF);
  static const Color blueTintLight = Color(0xFFE3EFFF);
  static const Color softBlueSurface = Color(0xFFE8F1FC);
  static const Color inputBlueBg = Color(0xFFF1F6FD);
  static const Color softBlueLight = Color(0xFFBFD7FF);
  static const Color softBlueAccent = Color(0xFFD6E4FF);

  // Skyline Silhouettes
  static const Color skylineTint = Color(0xFFE2EDF9);
  static const Color skylineFade = Color(0xFFEAF2FB);
  static const Color skylineShade = Color(0xFFD6E6F7);

  // ==========================================
  // BORDERS, DIVIDERS & OUTLINES
  // ==========================================
  static const Color border = Color(0xFFD6DFE9);
  static const Color borderLight = Color(0xFFE8EEF5);
  static const Color bannerBorder = Color(0xFFD8E7FF);
  static const Color divider = Color(0xFFEDF2F7);
  static const Color borderSubtle = Color(0xFFE2EAF2);
  static const Color borderCard = Color(0xFFE5ECF4);
  static const Color borderCardLight = Color(0xFFD6E3F2);
  static const Color borderInput = Color(0xFFD8E2EC);
  static const Color borderGray = Color(0xFFE2EBF4);
  static const Color borderMuted = Color(0xFFD6E2EE);
  static const Color borderSlate = Color(0xFFD6E2F0);
  static const Color borderContainer = Color(0xFFDCE6F2);
  static const Color borderInfoBox = Color(0xFFDCE8F6);
  static const Color borderSplash = Color(0xFFDCE8F8);
  static const Color borderSubtitle = Color(0xFFDCE5EE);
  static const Color borderBlueLight = Color(0xFFD6E4F7);
  static const Color borderBlueSubtle = Color(0xFFD6E9FE);
  static const Color borderBlueAccent = Color(0xFFC7DCF3);
  static const Color borderBlueCard = Color(0xFFB5D3F9);
  static const Color borderBlueContainer = Color(0xFFC7DEFA);
  static const Color slateBorder = Color(0xFFCBD5E1);
  static const Color slateBorderLight = Color(0xFFE2E8F0);
  static const Color grayBorderSubtle = Color(0xFFE2E9F0);
  static const Color grayBorderMuted = Color(0xFFD1D5DB);
  static const Color graySubtleBorder = Color(0xFFEEF2F6);
  static const Color checkboxBorder = Color(0xFFC4D1DF);
  static const Color avatarBorder = Color(0xFFCBE0F8);
  static const Color pinBorder = Color(0xFFB4C8E0);
  static const Color otpBoxBorder = Color(0xFFD4E0ED);
  static const Color inputBorderSoft = Color(0xFFD4DFEB);
  static const Color pillBorder = Color(0xFFE2EAF4);
  static const Color progressTrack = Color(0xFFD3E0EA);
  static const Color progressBlueFill = Color(0xFFD3E4FD);
  static const Color dotInactive = Color(0xFFD4DFEE);

  // ==========================================
  // TEXT COLORS
  // ==========================================
  static const Color textPrimary = Color(0xFF0C2340);
  static const Color textSecondary = Color(0xFF62738D);
  static const Color textMuted = Color(0xFF8C9BAE);
  static const Color textLight = Color(0xFFFFFFFF);
  static const Color textSlate = Color(0xFF64748B);
  static const Color textSlateDark = Color(0xFF475569);
  static const Color textGray = Color(0xFF6B7280);
  static const Color textSubdued = Color(0xFF8697AB);
  static const Color textGrayMedium = Color(0xFF7E8F9E);
  static const Color textGrayDark = Color(0xFF78889B);
  static const Color textNavySecondary = Color(0xFF6B7E93);
  static const Color textSecondarySlate = Color(0xFF5E6E82);
  static const Color textHint = Color(0xFF8B9BB0);
  static const Color inputHintText = Color(0xFF8B9CB3);
  static const Color hintGrayText = Color(0xFF9AA9BC);
  static const Color secondaryHint = Color(0xFF8A9BAE);
  static const Color slateGrayMuted = Color(0xFF90A3B8);
  static const Color slateGray400 = Color(0xFF94A3B8);
  static const Color neutralIcon = Color(0xFFB0C0D0);

  // ==========================================
  // STOCK & TRADING COLORS
  // ==========================================
  // Green / Profit / Buy
  static const Color stockGreen = Color(0xFF059669);
  static const Color stockGreenBg = Color(0xFFE8FAF2);
  static const Color stockGreenLight = Color(0xFFE6FAF1);
  static const Color stockGreenBorder = Color(0xFFB4E7D0);
  static const Color stockGreenVibrant = Color(0xFF00BA66);
  static const Color stockGreenBright = Color(0xFF00E676);
  static const Color greenDark = Color(0xFF047857);
  static const Color emeraldGreen = Color(0xFF10B981);
  static const Color forestGreen = Color(0xFF16A34A);
  static const Color greenSoftBorder = Color(0xFFB9EED2);
  static const Color mintGreenSoftBg = Color(0xFFE6FAF2);
  static const Color mintGreenLightBg = Color(0xFFE8F8F0);
  static const Color softMintBg = Color(0xFFE8FAF0);
  static const Color greenLightTint = Color(0xFFEDFBF0);

  // Red / Loss / Sell
  static const Color stockRed = Color(0xFFDC2626);
  static const Color stockRedBg = Color(0xFFFDE8E8);
  static const Color stockRedLight = Color(0xFFFFF1F2);
  static const Color stockRedBorder = Color(0xFFFCA5A5);

  // Amber / Warning / Holding
  static const Color stockAmber = Color(0xFFD97706);
  static const Color stockAmberBg = Color(0xFFFEF3C7);
  static const Color stockAmberBorder = Color(0xFFFDE68A);
  static const Color deepAmber = Color(0xFFB45309);
  static const Color amberLightSurface = Color(0xFFFFFBEB);

  // Orange
  static const Color stockOrange = Color(0xFFEA580C);
  static const Color stockOrangeBg = Color(0xFFFFF2EC);

  // Purple / Escrow / Derivative
  static const Color stockPurple = Color(0xFF7C3AED);
  static const Color stockPurpleBg = Color(0xFFF5F3FF);
  static const Color stockPurpleBorder = Color(0xFFDDD6FE);
  static const Color purpleSoftTint = Color(0xFFF2EDFF);
  static const Color violetAccent = Color(0xFF8B5CF6);

  // Teal / Bond
  static const Color stockTeal = Color(0xFF0D9488);
  static const Color stockTealBg = Color(0xFFE6FAF7);

  // Blue / Info
  static const Color stockBlue = Color(0xFF0066FF);
  static const Color stockBlueBg = Color(0xFFEFF6FF);
  static const Color stockBlueBorder = Color(0xFFBFDBFE);
  static const Color softBlueChipBg = Color(0xFFDBEAFE);

  // ==========================================
  // ICON COLORS & BACKGROUNDS
  // ==========================================
  static const Color iconBlue = Color(0xFF0066FF);
  static const Color iconGreen = Color(0xFF059669);
  static const Color iconPurple = Color(0xFF7C3AED);
  static const Color iconTeal = Color(0xFF0D9488);
  static const Color iconAmber = Color(0xFFF59E0B);

  static const Color iconBgBlue = Color(0xFFE3F0FF);
  static const Color iconBgGreen = Color(0xFFE5F9F1);
  static const Color iconBgPurple = Color(0xFFF0ECFF);
  static const Color iconBgTeal = Color(0xFFE6FAF7);
  static const Color iconBgAmber = Color(0xFFFFFBEB);

  // Common Constants
  static const Color transparent = Colors.transparent;
  static const Color black = Colors.black;
}
