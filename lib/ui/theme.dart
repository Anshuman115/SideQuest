import 'package:flutter/material.dart';

@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.page,
    required this.band,
    required this.ink,
    required this.inkSoft,
    required this.line,
    required this.edge,
    required this.link,
    required this.fails,
    required this.fits,
    required this.costs,
  });

  static const light = AppColors(
    page: Color(0xFFF4F6F8),
    band: Color(0xFFFFFFFF),
    ink: Color(0xFF15202B),
    inkSoft: Color(0xFF4A5865),
    line: Color(0xFFC6CFD7),
    edge: Color(0xFF7A8894),
    link: Color(0xFF1F5FBF),
    fails: Color(0xFFB3261E),
    fits: Color(0xFF1B6E46),
    costs: Color(0xFF8A5A00),
  );
  static const dark = AppColors(
    page: Color(0xFF11171D),
    band: Color(0xFF19212A),
    ink: Color(0xFFE8EDF1),
    inkSoft: Color(0xFFA3B0BB),
    line: Color(0xFF35414C),
    edge: Color(0xFF6F7E8B),
    link: Color(0xFF8AB4F8),
    fails: Color(0xFFFF9C92),
    fits: Color(0xFF7FD1A4),
    costs: Color(0xFFE9BC6A),
  );

  final Color page;

  /// Behind drawings, sheets and text fields.
  final Color band;
  final Color ink;
  final Color inkSoft;

  /// Dividers only. Too faint for the outline of a control.
  final Color line;
  final Color edge;
  final Color link;
  final Color fails;
  final Color fits;
  final Color costs;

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
}

ThemeData appTheme(Brightness brightness) {
  final colors = brightness == Brightness.light
      ? AppColors.light
      : AppColors.dark;

  TextStyle style(double size, double height, FontWeight weight) => TextStyle(
    fontFamily: 'IBM Plex Sans',
    fontSize: size,
    height: height / size,
    fontWeight: weight,
    letterSpacing: 0,
    color: colors.ink,
  );
  final body = style(16, 24, FontWeight.w400);
  final small = style(14, 20, FontWeight.w400);
  final strong = style(16, 24, FontWeight.w600);
  final text = TextTheme(
    headlineSmall: style(22, 29, FontWeight.w500),
    titleLarge: style(20, 26, FontWeight.w600),
    titleMedium: style(17, 23, FontWeight.w600),
    titleSmall: strong,
    bodyLarge: body,
    bodyMedium: small,
    bodySmall: small.copyWith(color: colors.inkSoft),
    labelLarge: strong,
    labelMedium: style(13, 16, FontWeight.w400),
    labelSmall: style(13, 16, FontWeight.w400),
  );
  const shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(4)),
  );
  OutlineInputBorder fieldBorder(Color color, double width) =>
      OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(4)),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    brightness: brightness,
    fontFamily: 'IBM Plex Sans',
    textTheme: text,
    scaffoldBackgroundColor: colors.page,
    splashFactory: InkRipple.splashFactory,
    splashColor: colors.ink.withValues(alpha: .06),
    highlightColor: colors.ink.withValues(alpha: .04),
    focusColor: colors.link.withValues(alpha: .16),
    extensions: [colors],
    colorScheme: ColorScheme(
      brightness: brightness,
      primary: colors.ink,
      onPrimary: colors.page,
      secondary: colors.link,
      onSecondary: colors.page,
      error: colors.fails,
      onError: colors.page,
      surface: colors.page,
      onSurface: colors.ink,
      onSurfaceVariant: colors.inkSoft,
      surfaceContainerHighest: colors.band,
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
        side: BorderSide(color: colors.edge),
        shape: shape,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        textStyle: body.copyWith(fontWeight: FontWeight.w500),
        foregroundColor: colors.link,
        shape: shape,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      backgroundColor: colors.page,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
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
            ? style(13, 16, FontWeight.w600)
            : style(13, 16, FontWeight.w400).copyWith(color: colors.inkSoft),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.band,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(),
      showDragHandle: true,
      dragHandleColor: colors.edge,
      elevation: 0,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.band,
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
      fillColor: colors.band,
      hintStyle: body.copyWith(color: colors.inkSoft),
      labelStyle: body.copyWith(color: colors.inkSoft),
      helperStyle: text.bodySmall,
      errorStyle: small.copyWith(color: colors.fails),
      errorMaxLines: 4,
      helperMaxLines: 4,
      contentPadding: const EdgeInsets.all(14),
      enabledBorder: fieldBorder(colors.edge, 1),
      disabledBorder: fieldBorder(colors.line, 1),
      focusedBorder: fieldBorder(colors.link, 2),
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
