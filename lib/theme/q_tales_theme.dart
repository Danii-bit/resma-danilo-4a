import 'package:flutter/material.dart';

import '../ui/design/q_tales_tokens.dart';

/// The app theme, built from the shared design tokens.
///
/// Everything here is derived from [QTalesColors] / [QTalesType] so that a
/// palette change is a one-file edit and no screen carries its own colour.
class QTalesTheme {
  static ThemeData theme() => _theme;

  static final ThemeData _theme = _build();

  static ThemeData _build() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: QTalesColors.primary,
      onPrimary: Colors.white,
      primaryContainer: QTalesColors.primarySoft,
      onPrimaryContainer: QTalesColors.primaryInk,
      secondary: QTalesColors.secondary,
      onSecondary: Colors.white,
      secondaryContainer: QTalesColors.secondarySoft,
      onSecondaryContainer: QTalesColors.primaryDeep,
      tertiary: QTalesColors.goldBright,
      onTertiary: QTalesColors.goldInk,
      tertiaryContainer: QTalesColors.goldSoft,
      onTertiaryContainer: QTalesColors.goldInk,
      error: QTalesColors.danger,
      onError: Colors.white,
      errorContainer: QTalesColors.dangerSoft,
      onErrorContainer: Color(0xFF6E2517),
      surface: QTalesColors.card,
      onSurface: QTalesColors.ink,
      surfaceContainerHighest: QTalesColors.parchment,
      onSurfaceVariant: QTalesColors.inkMuted,
      outline: QTalesColors.border,
      outlineVariant: Color(0xFFD8E8F4),
      shadow: Color(0x33123A5A),
      scrim: Color(0x66102840),
      inverseSurface: QTalesColors.inkStrong,
      onInverseSurface: QTalesColors.inkOnDark,
      inversePrimary: QTalesColors.goldBright,
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: QTalesColors.paper,
      canvasColor: QTalesColors.canvas,
      splashFactory: InkSparkle.splashFactory,
      visualDensity: VisualDensity.standard,
    );

    return base.copyWith(
      // Every style carries its own colour. Nothing in the app is allowed to
      // inherit a text colour from an ambient style, because that is how text
      // ends up white on a light card.
      textTheme: base.textTheme.copyWith(
        displaySmall: QTalesType.display.copyWith(
          color: QTalesColors.inkStrong,
        ),
        headlineMedium: QTalesType.headline.copyWith(
          color: QTalesColors.inkStrong,
        ),
        headlineSmall: QTalesType.headline.copyWith(
          fontSize: 21,
          color: QTalesColors.inkStrong,
        ),
        titleLarge: QTalesType.title.copyWith(color: QTalesColors.inkStrong),
        titleMedium: QTalesType.titleSmall.copyWith(
          color: QTalesColors.inkStrong,
        ),
        titleSmall: QTalesType.label.copyWith(color: QTalesColors.ink),
        bodyLarge: QTalesType.body.copyWith(color: QTalesColors.ink),
        bodyMedium: QTalesType.body.copyWith(color: QTalesColors.ink),
        bodySmall: QTalesType.bodySmall.copyWith(color: QTalesColors.inkSoft),
        labelLarge: QTalesType.label.copyWith(color: QTalesColors.ink),
        labelMedium: QTalesType.caption.copyWith(color: QTalesColors.inkSoft),
        labelSmall: QTalesType.caption.copyWith(
          fontSize: 11,
          color: QTalesColors.inkMuted,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: QTalesColors.inkStrong,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'Baloo2',
          fontWeight: FontWeight.w700,
          fontSize: 19,
          height: 1.25,
          color: QTalesColors.inkStrong,
        ),
        iconTheme: IconThemeData(color: QTalesColors.ink),
      ),
      cardTheme: const CardThemeData(
        color: QTalesColors.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(QTalesRadius.lg)),
          side: BorderSide(color: QTalesColors.border, width: 1.4),
        ),
      ),
      listTileTheme: base.listTileTheme.copyWith(
        textColor: QTalesColors.inkStrong,
        iconColor: QTalesColors.primary,
        titleTextStyle: QTalesType.titleSmall.copyWith(
          color: QTalesColors.inkStrong,
        ),
        subtitleTextStyle: QTalesType.caption.copyWith(
          color: QTalesColors.inkMuted,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.white;
          }
          return QTalesColors.inkMuted;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return QTalesColors.primary;
          }
          return QTalesColors.parchment;
        }),
        trackOutlineColor: WidgetStateProperty.all(QTalesColors.border),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return QTalesColors.primary;
          }
          return QTalesColors.inkMuted;
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return QTalesColors.primary;
          }
          return Colors.transparent;
        }),
        checkColor: const WidgetStatePropertyAll(Colors.white),
        side: const BorderSide(color: QTalesColors.inkMuted, width: 1.6),
      ),
      sliderTheme: base.sliderTheme.copyWith(
        activeTrackColor: QTalesColors.primary,
        inactiveTrackColor: QTalesColors.parchment,
        thumbColor: QTalesColors.primary,
        overlayColor: QTalesColors.primary.withValues(alpha: 0.12),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: QTalesColors.card,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontFamily: 'Baloo2',
          fontWeight: FontWeight.w800,
          fontSize: 21,
          color: QTalesColors.inkStrong,
        ),
        contentTextStyle: TextStyle(
          fontFamily: 'Nunito',
          fontSize: 16,
          height: 1.45,
          color: QTalesColors.ink,
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: QTalesColors.border,
        thickness: 1.4,
        space: 1.4,
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: QTalesColors.surfaceMuted,
        selectedColor: QTalesColors.goldSoft,
        checkmarkColor: QTalesColors.goldInk,
        side: const BorderSide(color: QTalesColors.border, width: 1.2),
        labelStyle: QTalesType.label.copyWith(color: QTalesColors.ink),
        secondaryLabelStyle: QTalesType.label.copyWith(
          color: QTalesColors.inkMuted,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        shape: const StadiumBorder(),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return QTalesColors.goldSoft;
            }
            return QTalesColors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return QTalesColors.goldInk;
            }
            return QTalesColors.inkSoft;
          }),
          side: WidgetStateProperty.all(
            const BorderSide(color: QTalesColors.border, width: 1.4),
          ),
          textStyle: WidgetStateProperty.all(
            QTalesType.label.copyWith(fontSize: 15),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QTalesColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        // The hint is lighter than the entered text but still well above the
        // 4.5:1 line; the entered text itself is set explicitly at every
        // field so it can never inherit a light colour.
        hintStyle: QTalesType.bodySmall.copyWith(color: QTalesColors.inkMuted),
        labelStyle: QTalesType.label.copyWith(color: QTalesColors.inkSoft),
        floatingLabelStyle: QTalesType.label.copyWith(
          color: QTalesColors.primary,
        ),
        helperStyle: QTalesType.caption.copyWith(color: QTalesColors.inkMuted),
        errorStyle: QTalesType.caption.copyWith(color: QTalesColors.danger),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          borderSide: const BorderSide(color: QTalesColors.border, width: 1.4),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          borderSide: const BorderSide(color: QTalesColors.border, width: 1.4),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(QTalesRadius.md),
          borderSide: const BorderSide(color: QTalesColors.primary, width: 2.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: QTalesColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: QTalesColors.lockedSoft,
          disabledForegroundColor: QTalesColors.inkMuted,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: QTalesType.titleSmall.copyWith(fontSize: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(QTalesRadius.lg),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: QTalesColors.goldBright,
          foregroundColor: QTalesColors.inkStrong,
          disabledBackgroundColor: QTalesColors.lockedSoft,
          disabledForegroundColor: QTalesColors.inkMuted,
          elevation: 0,
          minimumSize: const Size(0, 52),
          padding: const EdgeInsets.symmetric(horizontal: 22),
          textStyle: QTalesType.titleSmall.copyWith(fontSize: 17),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(QTalesRadius.lg),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: QTalesColors.primary,
          minimumSize: const Size(0, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: QTalesType.titleSmall,
          side: const BorderSide(color: QTalesColors.primary, width: 1.8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(QTalesRadius.lg),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: QTalesColors.primary,
          textStyle: QTalesType.label.copyWith(fontSize: 15),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(foregroundColor: QTalesColors.ink),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: QTalesColors.goldBright,
        linearTrackColor: QTalesColors.parchment,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: QTalesColors.inkStrong,
        contentTextStyle: QTalesType.bodySmall.copyWith(color: Colors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(QTalesRadius.md),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: QTalesColors.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: QTalesColors.inkStrong,
          borderRadius: BorderRadius.circular(QTalesRadius.sm),
        ),
        textStyle: QTalesType.caption.copyWith(color: Colors.white),
      ),
    );
  }
}
