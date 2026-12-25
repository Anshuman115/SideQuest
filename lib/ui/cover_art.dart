import 'dart:math';

import 'package:flutter/material.dart';

import '../content/quest.dart';
import 'cover.dart';

/// The shapes of a topic: coins that overlap, shelves, a queue, a broken ring.
class CoverArt extends StatelessWidget {
  const CoverArt(this.cover, {required this.size, super.key});
  final Cover cover;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ArtPainter(cover));
}

/// The shapes of a topic on its color, at the start of a row.
class TopicThumb extends StatelessWidget {
  const TopicThumb(this.domain, {super.key});
  final Domain domain;

  @override
  Widget build(BuildContext context) {
    final cover = Cover.of(domain, Theme.of(context).brightness);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: cover.field,
        borderRadius: const BorderRadius.all(Radius.circular(12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: CoverArt(cover, size: 36),
      ),
    );
  }
}

class _ArtPainter extends CustomPainter {
  const _ArtPainter(this.cover);
  final Cover cover;

  @override
  void paint(Canvas canvas, Size size) {
    // Every drawing is made on a square of 200.
    canvas.scale(size.width / 200);
    final first = Paint()..color = cover.shape1;
    final second = Paint()..color = cover.shape2;
    final third = Paint()..color = cover.shape3;

    void circle(double x, double y, double radius, Paint paint) =>
        canvas.drawCircle(Offset(x, y), radius, paint);
    void box(
      double left,
      double top,
      double width,
      double height,
      double corner,
      Paint paint,
    ) => canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left, top, width, height),
        Radius.circular(corner),
      ),
      paint,
    );
    void arc(
      Offset center,
      double radius,
      double start,
      double sweep,
      Color color,
    ) => canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      start,
      sweep,
      false,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 22
        ..strokeCap = StrokeCap.round,
    );

    switch (cover.domain) {
      case Domain.payments:
        final left = Path()
          ..addOval(Rect.fromCircle(center: const Offset(71, 100), radius: 66));
        final right = Path()
          ..addOval(
            Rect.fromCircle(center: const Offset(129, 100), radius: 66),
          );
        canvas
          ..drawPath(left, first)
          ..drawPath(right, second)
          ..drawPath(Path.combine(PathOperation.intersect, left, right), third);
      case Domain.data:
        for (final (index, paint) in [first, second, first].indexed) {
          final top = 22.0 + 56 * index;
          box(22, top, 156, 44, 22, paint);
          circle(44, top + 22, 10, third);
        }
      case Domain.caching:
        box(16, 16, 168, 168, 20, first);
        box(84, 16, 100, 100, 20, second);
        box(134, 16, 50, 50, 16, third);
      case Domain.queues:
        for (var i = 0; i < 3; i++) {
          box(6 + 42.0 * i, 66, 34, 68, 17, first);
        }
        box(132, 24, 60, 152, 30, second);
        circle(162, 146, 19, third);
      case Domain.reliability:
        const center = Offset(100, 100);
        arc(center, 80, -pi / 2, 5 * pi / 3, cover.shape1);
        arc(center, 80, -2.42, .42, cover.shape3);
        circle(100, 100, 30, second);
      case Domain.networking:
        canvas.drawPath(
          Path()
            ..moveTo(40, 150)
            ..lineTo(100, 46)
            ..lineTo(162, 150)
            ..close(),
          Paint()
            ..color = cover.shape1
            ..style = PaintingStyle.stroke
            ..strokeWidth = 12
            ..strokeJoin = StrokeJoin.round,
        );
        circle(40, 150, 30, first);
        circle(100, 46, 38, second);
        circle(162, 150, 22, third);
      case Domain.releases:
        box(14, 126, 54, 58, 12, first);
        box(74, 76, 54, 108, 12, first);
        box(134, 16, 54, 168, 12, second);
        circle(161, 43, 14, third);
      case Domain.security:
        circle(100, 100, 80, first);
        circle(100, 86, 27, third);
        canvas.drawPath(
          Path()
            ..moveTo(88, 98)
            ..lineTo(112, 98)
            ..lineTo(126, 152)
            ..lineTo(74, 152)
            ..close(),
          third,
        );
      case Domain.realTime:
        const source = Offset(34, 166);
        arc(source, 148, -pi / 2, pi / 2, cover.shape1);
        arc(source, 104, -pi / 2, pi / 2, cover.shape1);
        arc(source, 60, -pi / 2, pi / 2, cover.shape2);
        circle(34, 166, 24, third);
    }
  }

  @override
  bool shouldRepaint(_ArtPainter old) => cover != old.cover;
}
