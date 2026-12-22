import 'dart:math';

import 'package:flutter/material.dart';

import '../content/picture.dart';
import '../ui/theme.dart';
import '../ui/verdict_style.dart';

class MessagesView extends StatelessWidget {
  const MessagesView(this.picture, {required this.shown, super.key});
  final Messages picture;
  final int shown;

  @override
  Widget build(BuildContext context) {
    final painter = _MessagesPainter(
      picture: picture,
      shown: shown,
      colors: context.colors,
      style: context.text.labelMedium!,
      scaler: MediaQuery.textScalerOf(context),
    );
    return CustomPaint(painter: painter, size: Size.fromHeight(painter.height));
  }
}

class _MessagesPainter extends CustomPainter {
  _MessagesPainter({
    required this.picture,
    required this.shown,
    required this.colors,
    required this.style,
    required this.scaler,
  });

  final Messages picture;
  final int shown;
  final AppColors colors;
  final TextStyle style;
  final TextScaler scaler;

  static const _noteEdge = 6.0;

  double get _line => scaler.scale(16);
  double get _header => _line + 10;
  double get _signalRow => _line + 20;
  double get _noteRow => _line + 2 * _noteEdge + 8;

  double get height =>
      _header +
      picture.signals.fold(
        8.0,
        (sum, signal) => sum + (signal.isNote ? _noteRow : _signalRow),
      );

  @override
  void paint(Canvas canvas, Size size) {
    final names = [
      for (final actor in picture.actors)
        _text(actor, colors.ink, FontWeight.w600),
    ];
    // The outer lanes sit under the middle of their names, so the names start
    // and end at the edges of the drawing.
    final first = names.first.width / 2;
    final last = size.width - names.last.width / 2;
    double lane(int actor) =>
        first + (last - first) * actor / (picture.actors.length - 1);

    final lanePaint = Paint()
      ..color = colors.line
      ..strokeWidth = 1;
    for (final (index, name) in names.indexed) {
      final x = lane(index);
      name.paint(canvas, Offset(x - name.width / 2, 0));
      canvas.drawLine(
        Offset(x, _header - 4),
        Offset(x, size.height),
        lanePaint,
      );
      name.dispose();
    }

    var top = _header;
    for (final signal in picture.signals.take(shown)) {
      if (signal.isNote) {
        _note(canvas, size, signal, lane(signal.from), top);
        top += _noteRow;
      } else {
        _signal(canvas, size, signal, lane(signal.from), lane(signal.to), top);
        top += _signalRow;
      }
    }
  }

  void _note(Canvas canvas, Size size, Signal signal, double x, double top) {
    final color = signal.tone.color(colors);
    final label = _text(signal.tone.mark(signal.text), color, FontWeight.w600);
    final width = label.width + 16;
    final left = _within(x - width / 2, width, size);
    final box = Rect.fromLTWH(left, top + 6, width, _line + _noteEdge);
    canvas
      ..drawRect(box, Paint()..color = colors.band)
      ..drawRect(
        box,
        Paint()
          ..color = signal.tone == Tone.plain ? colors.edge : color
          ..style = PaintingStyle.stroke,
      );
    label
      ..paint(canvas, Offset(left + 8, top + 6 + _noteEdge / 2))
      ..dispose();
  }

  void _signal(
    Canvas canvas,
    Size size,
    Signal signal,
    double from,
    double to,
    double top,
  ) {
    final color = signal.tone.color(colors);
    final label = _text(
      signal.lost ? '× ${signal.text}, lost' : signal.tone.mark(signal.text),
      color,
      signal.tone == Tone.plain ? FontWeight.w400 : FontWeight.w600,
    );
    final left = _within((from + to) / 2 - label.width / 2, label.width, size);
    canvas.drawRect(
      Rect.fromLTWH(left - 3, top, label.width + 6, label.height),
      Paint()..color = colors.band,
    );
    label
      ..paint(canvas, Offset(left, top))
      ..dispose();

    final y = top + _line + 6;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final way = to > from ? 1.0 : -1.0;
    if (signal.lost) {
      final end = from + (to - from) * .55;
      for (var x = from; (end - x) * way > 0; x += 8 * way) {
        final dash = min(5, (end - x).abs()) * way;
        canvas.drawLine(Offset(x, y), Offset(x + dash, y), paint);
      }
      final x = end + 6 * way;
      canvas
        ..drawLine(Offset(x - 4, y - 4), Offset(x + 4, y + 4), paint)
        ..drawLine(Offset(x - 4, y + 4), Offset(x + 4, y - 4), paint);
      return;
    }
    canvas
      ..drawLine(Offset(from, y), Offset(to - 1.5 * way, y), paint)
      ..drawPath(
        Path()
          ..moveTo(to - 7 * way, y - 4)
          ..lineTo(to - 1.5 * way, y)
          ..lineTo(to - 7 * way, y + 4),
        paint,
      );
  }

  double _within(double left, double width, Size size) =>
      max(0, min(left, size.width - width));

  TextPainter _text(String text, Color color, FontWeight weight) => TextPainter(
    text: TextSpan(
      text: text,
      style: style.copyWith(color: color, fontWeight: weight),
    ),
    textDirection: TextDirection.ltr,
    textScaler: scaler,
    maxLines: 1,
  )..layout();

  @override
  bool shouldRepaint(_MessagesPainter old) =>
      shown != old.shown ||
      picture != old.picture ||
      colors != old.colors ||
      scaler != old.scaler;
}
