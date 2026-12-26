import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'cover.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.page,
    required this.sheet,
    required this.card,
    required this.bar,
    required this.canvas,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.edge,
    required this.fails,
    required this.fits,
    required this.costs,
    required this.shadow,
  });

  static const light = AppColors(
    page: Color(0xFFF1F0F4),
    sheet: Color(0xFFF1F0F4),
    card: Color(0xFFFFFFFF),
    bar: Color(0xFFFFFFFF),
    canvas: Color(0xFFFFFFFF),
    ink: Color(0xFF1A1C22),
    inkSoft: Color(0xFF585C68),
    line: Color(0xFFDCDDE4),
    edge: Color(0xFF7A7F8D),
    fails: Color(0xFFB3261E),
    fits: Color(0xFF1B6E46),
    costs: Color(0xFF8A5A00),
    shadow: [
      BoxShadow(color: Color(0x141A1C22), offset: Offset(0, 3), blurRadius: 10),
    ],
  );
  static const dark = AppColors(
    page: Color(0xFF14161B),
    sheet: Color(0xFF1D2027),
    card: Color(0xFF2A2E38),
    bar: Color(0xFF1D2027),
    canvas: Color(0xFF14161B),
    ink: Color(0xFFF4F3EF),
    inkSoft: Color(0xFFB6B9C2),
    line: Color(0xFF3D434F),
    edge: Color(0xFF7D8494),
    fails: Color(0xFFFF9184),
    fits: Color(0xFF7FD9A6),
    costs: Color(0xFFE9BC6A),
    shadow: [
      BoxShadow(color: Color(0x40000000), offset: Offset(0, 2), blurRadius: 6),
    ],
  );

  final Color page;

  /// Below the color of a cover.
  final Color sheet;
  final Color card;

  /// Behind the tabs and the main button.
  final Color bar;

  /// Behind drawings.
  final Color canvas;
  final Color ink;
  final Color inkSoft;

  /// Too faint for the outline of a control.
  final Color line;
  final Color edge;
  final Color fails;
  final Color fits;
  final Color costs;
  final List<BoxShadow> shadow;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension AppThemeContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  TextTheme get text => Theme.of(this).textTheme;

  /// Whether things that normally sit side by side have to stack.
  bool get hasLargeText => MediaQuery.textScalerOf(this).scale(16) > 22;

  /// A phone on its side or a tablet, where things go beside each other to
  /// save height.
  bool get isWide => MediaQuery.sizeOf(this).width >= 600;

  /// A phone on its side.
  bool get isShort => MediaQuery.sizeOf(this).height < 480;
}

ThemeData appTheme(Brightness brightness) {
  final colors = brightness == Brightness.light
      ? AppColors.light
      : AppColors.dark;

  TextStyle style(double size, double height, FontWeight weight) => TextStyle(
    fontFamily: 'Familjen Grotesk',
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: 0,
    color: colors.ink,
  );
  final body = style(16, 23, FontWeight.w400);
  final small = style(14, 19, FontWeight.w400);
  final strong = style(16, 22, FontWeight.w700);
  final text = TextTheme(
    headlineMedium: style(29, 33, FontWeight.w700),
    headlineSmall: style(21, 26, FontWeight.w600),
    titleLarge: style(22, 27, FontWeight.w700),
    titleMedium: style(19, 24, FontWeight.w700),
    titleSmall: strong,
    bodyLarge: body,
    bodyMedium: style(15, 20, FontWeight.w400),
    bodySmall: small.copyWith(color: colors.inkSoft),
    labelLarge: strong,
    labelMedium: style(13, 16, FontWeight.w400),
    labelSmall: style(13, 16, FontWeight.w400),
  );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(14)),
  );
  OutlineInputBorder fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    brightness: brightness,
    fontFamily: 'Familjen Grotesk',
    textTheme: text,
    scaffoldBackgroundColor: colors.page,
    splashFactory: InkRipple.splashFactory,
    splashColor: colors.ink.withValues(alpha: .06),
    highlightColor: colors.ink.withValues(alpha: .04),
    focusColor: colors.ink.withValues(alpha: .12),
    // Pages choose their own cover through [CoverTheme].
    extensions: [colors, Cover.of(Domain.payments, brightness)],
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.ink,
      onPrimary: colors.page,
      secondary: colors.ink,
      onSecondary: colors.page,
      error: colors.fails,
      onError: colors.page,
      surface: colors.page,
      onSurface: colors.ink,
      onSurfaceVariant: colors.inkSoft,
      surfaceContainerHighest: colors.card,
      outline: colors.edge,
      outlineVariant: colors.line,
    ),
    dividerTheme: DividerThemeData(color: colors.line, space: 1, thickness: 1),
    iconTheme: IconThemeData(color: colors.ink, size: 24),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.page,
      surfaceTintColor: Colors.transparent,
      foregroundColor: colors.ink,
      titleTextStyle: text.titleMedium,
      titleSpacing: 20,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: strong,
        disabledBackgroundColor: colors.line,
        disabledForegroundColor: colors.inkSoft,
        shape: shape,
        elevation: 0,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        textStyle: strong,
        foregroundColor: colors.ink,
        backgroundColor: colors.card,
        side: BorderSide(color: colors.line),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        textStyle: strong,
        foregroundColor: colors.ink,
        shape: shape,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 68,
      backgroundColor: colors.bar,
      surfaceTintColor: Colors.transparent,
      indicatorColor: colors.line,
      elevation: 0,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? colors.ink
              : colors.inkSoft,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? style(13, 16, FontWeight.w700)
            : style(13, 16, FontWeight.w400).copyWith(color: colors.inkSoft),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.sheet,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      showDragHandle: true,
      dragHandleColor: colors.edge,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.sheet,
      surfaceTintColor: Colors.transparent,
      shape: shape,
      elevation: 0,
      titleTextStyle: text.titleLarge,
      contentTextStyle: body,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: colors.ink,
      contentTextStyle: small.copyWith(color: colors.page),
      actionTextColor: colors.page,
      behavior: SnackBarBehavior.floating,
      shape: shape,
      elevation: 0,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colors.card,
      hintStyle: body.copyWith(color: colors.inkSoft),
      labelStyle: body.copyWith(color: colors.inkSoft),
      helperStyle: text.bodySmall,
      errorStyle: small.copyWith(color: colors.fails),
      errorMaxLines: 4,
      helperMaxLines: 4,
      contentPadding: const EdgeInsets.all(14),
      enabledBorder: fieldBorder(colors.line, 1),
      disabledBorder: fieldBorder(colors.line, 1),
      focusedBorder: fieldBorder(colors.ink, 2),
      errorBorder: fieldBorder(colors.fails, 1),
      focusedErrorBorder: fieldBorder(colors.fails, 2),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? colors.page : colors.edge,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? colors.ink : colors.page,
      ),
      trackOutlineColor: WidgetStateProperty.resolveWith(
        (states) =>
            states.contains(WidgetState.selected) ? colors.ink : colors.edge,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: colors.ink),
  );
}
