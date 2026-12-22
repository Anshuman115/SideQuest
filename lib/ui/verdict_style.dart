import 'package:flutter/material.dart';

import '../content/picture.dart';
import '../content/quest.dart';
import 'theme.dart';

/// Every verdict and tone has a symbol as well as a color.
extension VerdictStyle on Verdict {
  Color color(AppColors colors) => switch (this) {
    Verdict.fits => colors.fits,
    Verdict.costs => colors.costs,
    Verdict.breaks => colors.fails,
  };

  IconData get icon => switch (this) {
    Verdict.fits => Icons.check,
    Verdict.costs => Icons.balance,
    Verdict.breaks => Icons.close,
  };
}

extension ToneStyle on Tone {
  Color color(AppColors colors) => switch (this) {
    Tone.plain => colors.ink,
    Tone.bad => colors.fails,
    Tone.good => colors.fits,
  };

  String mark(String text) => switch (this) {
    Tone.plain => text,
    Tone.bad => '× $text',
    Tone.good => '✓ $text',
  };
}
