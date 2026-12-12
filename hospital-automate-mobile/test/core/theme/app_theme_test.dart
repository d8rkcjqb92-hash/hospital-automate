import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hms_mobile/core/theme/app_colors.dart';
import 'package:hms_mobile/core/theme/app_theme.dart';
import 'package:hms_mobile/core/theme/app_typography.dart';

void main() {
  test(
    'colour tokens equal the web values in src/index.css and the page CSS',
    () {
      expect(AppColors.brand600, const Color(0xFF186D79));
      expect(AppColors.brand950, const Color(0xFF0B272D));
      // Deep-teal page and cards: AppBackground.css (.hms-backdrop and
      // .hms-page-dark) and GuestHome.css.
      expect(AppColors.canvas, const Color(0xFF005455));
      expect(AppColors.card, const Color(0xFF03656A), reason: '--card-surface');
      expect(
        AppColors.cardRaised,
        const Color(0xFF02555A),
        reason: '--card-raised',
      );
      expect(AppColors.glass, const Color(0xFF03646A), reason: '.guest-glass');
      expect(AppColors.hero, const Color(0xFF004446), reason: '.guest-hero');
      expect(AppColors.ink900, const Color(0xFF172029));
    },
  );

  test('teal-surface tints match the web color-mix() results', () {
    // color-mix(in srgb, #258893 32%, #0b3f46)
    expect(AppColors.cardTintBrand, const Color(0xFF13565F));
    // color-mix(in srgb, #d9493c 30%, #0b3f46)
    expect(AppColors.cardTintDanger, const Color(0xFF494243));
  });

  test('the Material theme is built from HMS tokens, not a seed colour', () {
    final theme = AppTheme.light();

    expect(theme.colorScheme.primary, AppColors.brand600);
    expect(theme.scaffoldBackgroundColor, AppColors.canvas);
    expect(theme.dialogTheme.backgroundColor, AppColors.card);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTypography.fontFamily);
  });

  test('type styles set the variable font weight axis', () {
    final style = AppTypography.pageTitle();

    expect(style.fontSize, 22);
    expect(style.fontWeight, FontWeight.w600);
    expect(style.fontVariations?.single.value, 600);
  });
}
