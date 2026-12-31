import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pettravelpass/core/theme/app_colors.dart';
import 'package:pettravelpass/core/theme/app_spacing.dart';
import 'package:pettravelpass/core/theme/app_theme.dart';

void main() {
  test('light and dark themes expose Material 3 and semantic colors', () {
    final light = AppTheme.light;
    final dark = AppTheme.dark;

    expect(light.useMaterial3, isTrue);
    expect(dark.useMaterial3, isTrue);
    expect(light.brightness, Brightness.light);
    expect(dark.brightness, Brightness.dark);
    expect(light.extension<AppSemanticColors>(), isNotNull);
    expect(dark.extension<AppSemanticColors>(), isNotNull);
  });

  test('breakpoints adapt layout columns and padding', () {
    expect(AppBreakpoints.isCompact(400), isTrue);
    expect(AppBreakpoints.gridColumnsForWidth(400), 1);
    expect(AppBreakpoints.isMedium(960), isTrue);
    expect(AppBreakpoints.gridColumnsForWidth(960), 2);
    expect(AppBreakpoints.isExpanded(1366), isTrue);
    expect(AppBreakpoints.gridColumnsForWidth(1366), 3);
  });
}
