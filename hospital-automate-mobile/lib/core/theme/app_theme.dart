import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// The one Material theme for the app, built only from HMS tokens.
///
/// Material widgets (dialogs, sheets, menus, inputs, snack bars) are styled
/// like the web app's teal surfaces so a stock widget never shows a
/// different design language.
abstract final class AppTheme {
  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.brand600,
      onPrimary: Colors.white,
      primaryContainer: AppColors.brand100,
      onPrimaryContainer: AppColors.brand900,
      secondary: AppColors.accent600,
      onSecondary: Colors.white,
      error: AppColors.red600,
      onError: Colors.white,
      // Every Material surface is teal now (pickers, menus, sheets), so the
      // default text on it is light, never Material's dark ink.
      surface: AppColors.canvas,
      onSurface: AppColors.onCard,
      onSurfaceVariant: AppColors.onCardMuted,
      surfaceContainerLowest: AppColors.cardRaised,
      surfaceContainerLow: AppColors.cardRaised,
      surfaceContainer: AppColors.card,
      surfaceContainerHigh: AppColors.card,
      surfaceContainerHighest: AppColors.card,
      secondaryContainer: AppColors.surface,
      onSecondaryContainer: AppColors.brand800,
      outline: AppColors.onCardLineStrong,
      outlineVariant: AppColors.onCardLine,
      scrim: AppColors.scrim,
    );

    final text = TextTheme(
      headlineSmall: AppTypography.pageTitle(),
      titleLarge: AppTypography.style(
        18,
        weight: FontWeight.w600,
        height: 28,
        color: AppColors.onCard,
      ),
      titleMedium: AppTypography.style(
        16,
        weight: FontWeight.w600,
        height: 24,
        color: AppColors.onCard,
      ),
      titleSmall: AppTypography.cardTitle(color: AppColors.onCard),
      bodyLarge: AppTypography.style(15, height: 24, color: AppColors.onCard),
      bodyMedium: AppTypography.body(color: AppColors.onCard),
      bodySmall: AppTypography.small(color: AppColors.onCardMuted),
      labelLarge: AppTypography.body(
        weight: FontWeight.w500,
        color: AppColors.onCard,
      ),
      labelMedium: AppTypography.small(
        weight: FontWeight.w500,
        color: AppColors.onCanvasMuted,
      ),
      labelSmall: AppTypography.caption(
        weight: FontWeight.w500,
        color: AppColors.onCardMuted,
      ),
    );

    const onCardRounded = RoundedRectangleBorder(borderRadius: AppRadii.card);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: AppTypography.fontFamily,
      textTheme: text,
      scaffoldBackgroundColor: AppColors.canvas,
      // Hints (e.g. a dropdown's "Select doctor") on the teal inputs.
      hintColor: AppColors.onCardMuted,
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      iconTheme: const IconThemeData(color: AppColors.onCanvasMuted, size: 20),
      dividerTheme: const DividerThemeData(
        color: AppColors.onCardLine,
        thickness: 1,
        space: 1,
      ),
      // Modal.jsx: teal surface, rounded-2xl, bottom sheet on phones.
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(AppRadii.xxxl)),
        ),
        titleTextStyle: AppTypography.style(
          16,
          weight: FontWeight.w600,
          height: 24,
          color: AppColors.onCard,
        ),
        contentTextStyle: AppTypography.body(color: AppColors.onCard)
            .copyWith(height: 24 / 14),
        barrierColor: AppColors.ink950.withValues(alpha: 0.45),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: Color(0x730D1319),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.xxxl),
          ),
        ),
        showDragHandle: true,
        dragHandleColor: AppColors.onCardLineStrong,
      ),
      // Header popovers (`popoverPanel` inside the teal header): raised teal.
      popupMenuTheme: PopupMenuThemeData(
        color: AppColors.cardRaised,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.popover,
          side: BorderSide(color: AppColors.onCardLine),
        ),
        textStyle: AppTypography.small(),
        elevation: 8,
      ),
      cardTheme: const CardThemeData(
        color: AppColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: onCardRounded,
      ),
      // `.hms-input` inside the teal cards, as on the web: the same look as
      // HmsTextField, so a plain TextField or dropdown never shows white.
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.cardRaised,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x3,
          vertical: 13,
        ),
        hintStyle: AppTypography.body(color: AppColors.onCardMuted),
        labelStyle: AppTypography.body(color: AppColors.onCardMuted),
        floatingLabelStyle: AppTypography.small(
          weight: FontWeight.w500,
          color: AppColors.onCardMuted,
        ),
        border: _inputBorder(AppColors.onCardLineStrong),
        enabledBorder: _inputBorder(AppColors.onCardLineStrong),
        focusedBorder: _inputBorder(AppColors.brand300),
        disabledBorder: _inputBorder(AppColors.onCardLine),
        errorBorder: _inputBorder(AppColors.red500),
        focusedErrorBorder: _inputBorder(AppColors.red500),
      ),
      textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.onCard,
        selectionHandleColor: AppColors.brand300,
      ),
      datePickerTheme: const DatePickerThemeData(
        backgroundColor: AppColors.card,
        surfaceTintColor: Colors.transparent,
        headerForegroundColor: AppColors.onCard,
      ),
      timePickerTheme: const TimePickerThemeData(
        backgroundColor: AppColors.card,
      ),
      segmentedButtonTheme: _segmentedTheme(),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.ink900,
        contentTextStyle: AppTypography.body(color: Colors.white),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.card),
      ),
      chipTheme: _chipTheme(),
      // Dialog and picker actions (Cancel / OK) on the teal surfaces.
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AppColors.brand200),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.brand500,
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppColors.ink900,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        textStyle: AppTypography.caption(color: Colors.white),
      ),
    );
  }

  /// Filter chips sit on the teal canvas or a teal card, so the unselected
  /// chip is an outlined light-on-dark pill and the selected one is a white
  /// pill with dark teal text (Material's default ink text was unreadable).
  static ChipThemeData _chipTheme() {
    bool isSelected(Set<WidgetState> states) =>
        states.contains(WidgetState.selected);

    return ChipThemeData(
      color: WidgetStateProperty.resolveWith(
        (states) => isSelected(states) ? AppColors.surface : Colors.transparent,
      ),
      labelStyle: AppTypography.small(weight: FontWeight.w500).copyWith(
        color: WidgetStateColor.resolveWith(
          (states) =>
              isSelected(states) ? AppColors.brand800 : AppColors.onCanvas,
        ),
      ),
      checkmarkColor: AppColors.brand800,
      side: WidgetStateBorderSide.resolveWith(
        (states) => BorderSide(
          color: isSelected(states)
              ? AppColors.surface
              : AppColors.onCardLineStrong,
        ),
      ),
      iconTheme: const IconThemeData(color: AppColors.onCanvas, size: 16),
    );
  }

  /// Tab-like segmented buttons (Pharmacy, Billing) look like the filter
  /// chips: a white pill when selected, light outlined text otherwise.
  static SegmentedButtonThemeData _segmentedTheme() {
    bool isSelected(Set<WidgetState> states) =>
        states.contains(WidgetState.selected);
    return SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              isSelected(states) ? AppColors.surface : Colors.transparent,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) =>
              isSelected(states) ? AppColors.brand800 : AppColors.onCanvas,
        ),
        side: const WidgetStatePropertyAll(
          BorderSide(color: AppColors.onCardLineStrong),
        ),
        textStyle: WidgetStatePropertyAll(
          AppTypography.small(weight: FontWeight.w500),
        ),
        visualDensity: VisualDensity.compact,
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color) => OutlineInputBorder(
    borderRadius: AppRadii.input,
    borderSide: BorderSide(color: color),
  );
}
