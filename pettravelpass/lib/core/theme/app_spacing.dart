import 'package:material_ui/material_ui.dart';

/// Shared spacing scale across the app.
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  static const double maxContentWidth = 1040;
  static const double maxFormWidth = 720;

  static const EdgeInsets pagePaddingMobile = EdgeInsets.all(lg);
  static const EdgeInsets pagePaddingWide = EdgeInsets.symmetric(
    horizontal: xxl,
    vertical: xl,
  );
}

/// Shared corner radii.
abstract final class AppRadii {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double pill = 999;

  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius control = BorderRadius.all(Radius.circular(md));
  static const BorderRadius badge = BorderRadius.all(Radius.circular(pill));
}

/// Shared elevation conventions.
abstract final class AppElevation {
  static const double none = 0;
  static const double card = 0;
  static const double raised = 1;
  static const double overlay = 3;
}

/// Shared icon size conventions.
abstract final class AppIconSizes {
  static const double sm = 18;
  static const double md = 22;
  static const double lg = 28;
  static const double emptyState = 48;
}

/// Responsive layout breakpoints shared by Android and Web.
abstract final class AppBreakpoints {
  static const double compact = 600;
  static const double medium = 900;
  static const double expanded = 1200;

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < expanded;
  static bool isExpanded(double width) => width >= expanded;

  static EdgeInsets pagePaddingForWidth(double width) {
    return isCompact(width)
        ? AppSpacing.pagePaddingMobile
        : AppSpacing.pagePaddingWide;
  }

  static int gridColumnsForWidth(double width) {
    if (width >= expanded) return 3;
    if (width >= medium) return 2;
    return 1;
  }
}
