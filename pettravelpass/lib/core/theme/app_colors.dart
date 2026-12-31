import 'package:material_ui/material_ui.dart';

/// Core color tokens for PetTravelPass.
///
/// Calm teal anchors the trustworthy travel/care identity while warm amber
/// highlights reminders and pet-friendly accents.
abstract final class AppColors {
  // Brand seeds & accents
  static const Color primary = Color(0xFF0F6B6E);
  static const Color primaryDark = Color(0xFF6DD4D6);
  static const Color secondary = Color(0xFFD97736);
  static const Color secondaryDark = Color(0xFFF3B07A);
  static const Color tertiary = Color(0xFF2D5F8B);
  static const Color tertiaryDark = Color(0xFF96C5F0);

  // Neutrals — light
  static const Color lightBackground = Color(0xFFF6F8F8);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFEAF0F0);
  static const Color lightOutline = Color(0xFFCBD5D5);

  // Neutrals — dark
  static const Color darkBackground = Color(0xFF0E1415);
  static const Color darkSurface = Color(0xFF161F20);
  static const Color darkSurfaceVariant = Color(0xFF202C2E);
  static const Color darkOutline = Color(0xFF39494B);

  // Semantic status (light)
  static const Color success = Color(0xFF1E7E4E);
  static const Color successContainer = Color(0xFFD9F3E4);
  static const Color warning = Color(0xFF9A5B00);
  static const Color warningContainer = Color(0xFFFFEBC8);
  static const Color danger = Color(0xFFB3261E);
  static const Color dangerContainer = Color(0xFFFCE4E2);
  static const Color info = Color(0xFF1D5E96);
  static const Color infoContainer = Color(0xFFDCEBF8);

  // Semantic status (dark)
  static const Color successDark = Color(0xFF7FD9A8);
  static const Color successContainerDark = Color(0xFF163D2A);
  static const Color warningDark = Color(0xFFFFCA73);
  static const Color warningContainerDark = Color(0xFF472C00);
  static const Color dangerDark = Color(0xFFFFB4AB);
  static const Color dangerContainerDark = Color(0xFF4E1512);
  static const Color infoDark = Color(0xFF94C9FA);
  static const Color infoContainerDark = Color(0xFF123452);
}

/// Theme extension providing status colors consistently in light and dark modes.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.successContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.info,
    required this.infoContainer,
  });

  final Color success;
  final Color successContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color info;
  final Color infoContainer;

  static const AppSemanticColors light = AppSemanticColors(
    success: AppColors.success,
    successContainer: AppColors.successContainer,
    warning: AppColors.warning,
    warningContainer: AppColors.warningContainer,
    danger: AppColors.danger,
    dangerContainer: AppColors.dangerContainer,
    info: AppColors.info,
    infoContainer: AppColors.infoContainer,
  );

  static const AppSemanticColors dark = AppSemanticColors(
    success: AppColors.successDark,
    successContainer: AppColors.successContainerDark,
    warning: AppColors.warningDark,
    warningContainer: AppColors.warningContainerDark,
    danger: AppColors.dangerDark,
    dangerContainer: AppColors.dangerContainerDark,
    info: AppColors.infoDark,
    infoContainer: AppColors.infoContainerDark,
  );

  static AppSemanticColors of(BuildContext context) {
    return Theme.of(context).extension<AppSemanticColors>() ?? light;
  }

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? info,
    Color? infoContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) return this;
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t) ?? success,
      successContainer:
          Color.lerp(successContainer, other.successContainer, t) ??
          successContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
          warningContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerContainer:
          Color.lerp(dangerContainer, other.dangerContainer, t) ??
          dangerContainer,
      info: Color.lerp(info, other.info, t) ?? info,
      infoContainer:
          Color.lerp(infoContainer, other.infoContainer, t) ?? infoContainer,
    );
  }
}
