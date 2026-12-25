import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'theme.dart';

/// The colors of a topic, or of how a choice turned out.
@immutable
class Cover extends ThemeExtension<Cover> {
  const Cover({
    this.domain = Domain.payments,
    required this.field,
    required this.ink,
    required this.shape1,
    required this.shape2,
    required this.shape3,
    required this.accent,
    required this.onAccent,
  });

  factory Cover.of(Domain domain, Brightness brightness, [Verdict? verdict]) {
    final isLight = brightness == Brightness.light;
    final cover = verdict == null
        ? (isLight ? _light : _dark)[domain]!
        : (isLight ? _lightVerdicts : _darkVerdicts)[verdict]!;
    return cover._on(domain);
  }

  /// Whose shapes are drawn.
  final Domain domain;

  final Color field;
  final Color ink;
  final Color shape1;
  final Color shape2;
  final Color shape3;

  /// The main button and the chosen answer.
  final Color accent;
  final Color onAccent;

  Cover _on(Domain domain) => Cover(
    domain: domain,
    field: field,
    ink: ink,
    shape1: shape1,
    shape2: shape2,
    shape3: shape3,
    accent: accent,
    onAccent: onAccent,
  );

  @override
  Cover copyWith() => this;

  @override
  Cover lerp(Cover? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return Cover(
      domain: t < .5 ? domain : other.domain,
      field: mix(field, other.field),
      ink: mix(ink, other.ink),
      shape1: mix(shape1, other.shape1),
      shape2: mix(shape2, other.shape2),
      shape3: mix(shape3, other.shape3),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
    );
  }

  static const _light = {
    Domain.payments: Cover(
      field: Color(0xFFFFC53D),
      ink: Color(0xFF2B1D00),
      shape1: Color(0xFFFFF0C7),
      shape2: Color(0xFFF08A00),
      shape3: Color(0xFF2B1D00),
      accent: Color(0xFF2B1D00),
      onAccent: Color(0xFFFFE9B8),
    ),
    Domain.data: Cover(
      field: Color(0xFF2F5BEA),
      ink: Color(0xFFFFFFFF),
      shape1: Color(0xFF7F9FFB),
      shape2: Color(0xFFDBE5FF),
      shape3: Color(0xFF17317F),
      accent: Color(0xFF17317F),
      onAccent: Color(0xFFFFFFFF),
    ),
    Domain.caching: Cover(
      field: Color(0xFFFF8A5C),
      ink: Color(0xFF3A1003),
      shape1: Color(0xFFFFC2A8),
      shape2: Color(0xFFC9471C),
      shape3: Color(0xFFFFF3EE),
      accent: Color(0xFF3A1003),
      onAccent: Color(0xFFFFE2D6),
    ),
    Domain.queues: Cover(
      field: Color(0xFF0B7D6F),
      ink: Color(0xFFFFFFFF),
      shape1: Color(0xFF52BFAE),
      shape2: Color(0xFFD2F5EE),
      shape3: Color(0xFF0B7D6F),
      accent: Color(0xFF064A42),
      onAccent: Color(0xFFFFFFFF),
    ),
    Domain.reliability: Cover(
      field: Color(0xFFFFB1CD),
      ink: Color(0xFF450A26),
      shape1: Color(0xFFD92F6C),
      shape2: Color(0xFF6D1039),
      shape3: Color(0xFFFFFFFF),
      accent: Color(0xFF450A26),
      onAccent: Color(0xFFFFDFEC),
    ),
    Domain.networking: Cover(
      field: Color(0xFF6A49E0),
      ink: Color(0xFFFFFFFF),
      shape1: Color(0xFFA591F5),
      shape2: Color(0xFFE7E0FF),
      shape3: Color(0xFF2B1A6B),
      accent: Color(0xFF2B1A6B),
      onAccent: Color(0xFFFFFFFF),
    ),
    Domain.releases: Cover(
      field: Color(0xFFB5DD5B),
      ink: Color(0xFF1D2C04),
      shape1: Color(0xFFE4F5BD),
      shape2: Color(0xFF4F7A0B),
      shape3: Color(0xFFE4F5BD),
      accent: Color(0xFF1D2C04),
      onAccent: Color(0xFFEBF8D2),
    ),
    Domain.security: Cover(
      field: Color(0xFFE3C3AE),
      ink: Color(0xFF2E1A0F),
      shape1: Color(0xFF7D4A2B),
      shape2: Color(0xFF7D4A2B),
      shape3: Color(0xFFF8EBE2),
      accent: Color(0xFF2E1A0F),
      onAccent: Color(0xFFF7E6DC),
    ),
    Domain.realTime: Cover(
      field: Color(0xFF7FD0F7),
      ink: Color(0xFF04293D),
      shape1: Color(0xFFD9F2FF),
      shape2: Color(0xFF1275A5),
      shape3: Color(0xFF04293D),
      accent: Color(0xFF04293D),
      onAccent: Color(0xFFD6F1FF),
    ),
  };

  static const _dark = {
    Domain.payments: Cover(
      field: Color(0xFF4A3300),
      ink: Color(0xFFFFE9B8),
      shape1: Color(0xFFFFBF2E),
      shape2: Color(0xFFE07B00),
      shape3: Color(0xFFFFF3D6),
      accent: Color(0xFFFFBF2E),
      onAccent: Color(0xFF2B1D00),
    ),
    Domain.data: Cover(
      field: Color(0xFF14296B),
      ink: Color(0xFFDFE7FF),
      shape1: Color(0xFF3F6BFF),
      shape2: Color(0xFF8FB0FF),
      shape3: Color(0xFFFFFFFF),
      accent: Color(0xFF8FB0FF),
      onAccent: Color(0xFF0B1A4A),
    ),
    Domain.caching: Cover(
      field: Color(0xFF5A1F0B),
      ink: Color(0xFFFFE2D6),
      shape1: Color(0xFFC9471C),
      shape2: Color(0xFFFF7F4D),
      shape3: Color(0xFFFFD9C7),
      accent: Color(0xFFFF8F62),
      onAccent: Color(0xFF3A1003),
    ),
    Domain.queues: Cover(
      field: Color(0xFF063F3A),
      ink: Color(0xFFD3F7F0),
      shape1: Color(0xFF14907F),
      shape2: Color(0xFF3FD3BB),
      shape3: Color(0xFF063F3A),
      accent: Color(0xFF3FD3BB),
      onAccent: Color(0xFF04302C),
    ),
    Domain.reliability: Cover(
      field: Color(0xFF561234),
      ink: Color(0xFFFFDFEC),
      shape1: Color(0xFFE8467F),
      shape2: Color(0xFFFF9CC0),
      shape3: Color(0xFFFFE3EE),
      accent: Color(0xFFFF9CC0),
      onAccent: Color(0xFF450A26),
    ),
    Domain.networking: Cover(
      field: Color(0xFF33206F),
      ink: Color(0xFFE9E1FF),
      shape1: Color(0xFF7A56F0),
      shape2: Color(0xFFB39DFF),
      shape3: Color(0xFFFFFFFF),
      accent: Color(0xFFB39DFF),
      onAccent: Color(0xFF21124F),
    ),
    Domain.releases: Cover(
      field: Color(0xFF2C420B),
      ink: Color(0xFFEBF8D2),
      shape1: Color(0xFF6D9C1F),
      shape2: Color(0xFFB2E04D),
      shape3: Color(0xFF2C420B),
      accent: Color(0xFFB2E04D),
      onAccent: Color(0xFF1D2C04),
    ),
    Domain.security: Cover(
      field: Color(0xFF3B2A22),
      ink: Color(0xFFF7E6DC),
      shape1: Color(0xFFC98E68),
      shape2: Color(0xFFC98E68),
      shape3: Color(0xFF2A1C15),
      accent: Color(0xFFE0AA86),
      onAccent: Color(0xFF2E1A0F),
    ),
    Domain.realTime: Cover(
      field: Color(0xFF083C57),
      ink: Color(0xFFD6F1FF),
      shape1: Color(0xFF1787BB),
      shape2: Color(0xFF55C4F5),
      shape3: Color(0xFFE2F6FF),
      accent: Color(0xFF55C4F5),
      onAccent: Color(0xFF04293D),
    ),
  };

  static const _lightVerdicts = {
    Verdict.fits: Cover(
      field: Color(0xFF86DBA8),
      ink: Color(0xFF062B17),
      shape1: Color(0xFFD9F7E5),
      shape2: Color(0xFF1B7A49),
      shape3: Color(0xFF062B17),
      accent: Color(0xFF062B17),
      onAccent: Color(0xFFD9F7E5),
    ),
    Verdict.costs: Cover(
      field: Color(0xFFE6D9BB),
      ink: Color(0xFF2D2410),
      shape1: Color(0xFFF9F3E3),
      shape2: Color(0xFF9A7524),
      shape3: Color(0xFF2D2410),
      accent: Color(0xFF2D2410),
      onAccent: Color(0xFFF7F0DD),
    ),
    Verdict.breaks: Cover(
      field: Color(0xFFFF8D7E),
      ink: Color(0xFF3D0803),
      shape1: Color(0xFFFFD3CC),
      shape2: Color(0xFFB3261E),
      shape3: Color(0xFF3D0803),
      accent: Color(0xFF3D0803),
      onAccent: Color(0xFFFFE1DC),
    ),
  };

  static const _darkVerdicts = {
    Verdict.fits: Cover(
      field: Color(0xFF0B4B29),
      ink: Color(0xFFD9F7E5),
      shape1: Color(0xFF2F9A63),
      shape2: Color(0xFF7FD9A6),
      shape3: Color(0xFFE6FBEF),
      accent: Color(0xFFC9F5DA),
      onAccent: Color(0xFF0B4B29),
    ),
    Verdict.costs: Cover(
      field: Color(0xFF46433A),
      ink: Color(0xFFF7F0DD),
      shape1: Color(0xFFB79A54),
      shape2: Color(0xFFE6D3A1),
      shape3: Color(0xFFFFFBF0),
      accent: Color(0xFFF0E3C2),
      onAccent: Color(0xFF2D2410),
    ),
    Verdict.breaks: Cover(
      field: Color(0xFF5E130D),
      ink: Color(0xFFFFE1DC),
      shape1: Color(0xFFFF7361),
      shape2: Color(0xFFFFB3A8),
      shape3: Color(0xFFFFF0ED),
      accent: Color(0xFFFFE1DC),
      onAccent: Color(0xFF5E130D),
    ),
  };
}

extension CoverContext on BuildContext {
  Cover get cover => Theme.of(this).extension<Cover>()!;
}

/// Gives the app bar, the main button and the chosen answer below it the colors
/// of [domain], or of [verdict] once there is one. Without a [domain] they stay
/// plain.
class CoverTheme extends StatelessWidget {
  const CoverTheme({
    required this.domain,
    this.verdict,
    required this.child,
    super.key,
  });

  final Domain? domain;
  final Verdict? verdict;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedTheme(
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 250),
    data: _theme(Theme.of(context)),
    child: child,
  );

  ThemeData _theme(ThemeData theme) {
    if (domain == null) return theme;
    final cover = Cover.of(domain!, theme.brightness, verdict);
    final colors = theme.extension<AppColors>()!;
    final bar = theme.appBarTheme;
    return theme.copyWith(
      extensions: [colors, cover],
      scaffoldBackgroundColor: colors.sheet,
      colorScheme: theme.colorScheme.copyWith(
        primary: cover.accent,
        onPrimary: cover.onAccent,
      ),
      appBarTheme: bar.copyWith(
        backgroundColor: cover.field,
        foregroundColor: cover.ink,
        titleTextStyle: bar.titleTextStyle!.copyWith(color: cover.ink),
      ),
    );
  }
}

/// Text on the color of a cover.
class CoverText extends StatelessWidget {
  const CoverText(this.text, {required this.style, super.key});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: style!.copyWith(color: context.cover.ink));
}
