import 'dart:math';
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/semantics.dart';
import '../core/draw.dart';
import '../core/sprites.dart';
import '../core/theme.dart';
import 'scene.dart';

class ScenePainter extends CustomPainter {
  ScenePainter(this.s, this.art) : super(repaint: s);
  final Scene s;
  final Sprites art;

  @override
  void paint(Canvas c, Size size) {
    drawBackdrop(c, size, Offset(size.width / 2, s.floor - 190 * s.k));
    if (s.step == Step.ring) _ring(c);
    if (s.step == Step.pick) _bodies(c);
    if (s.step == Step.wrap) _wrap(c);
    drawBits(c, s.bits);
  }

  void _ring(Canvas c) {
    final k = s.k, t = s.since;
    // Drops in, bounces, stands.
    final y = Curves.bounceOut.transform(ramp(t, 0, 1.05));
    final at = s.ringAt - Offset(0, (1 - y) * s.size.height * .8);
    final foot = s.ringAt.dy + s.ringHeight * .5;
    drawShadow(
      c,
      Offset(s.ringAt.dx, foot - 1 * k),
      190 * k * y,
      26 * k,
      .2 * y,
    );
    drawShadow(
      c,
      Offset(s.ringAt.dx, foot - 5 * k),
      70 * k * y,
      9 * k,
      .38 * y,
    );
    drawObject(c, art['ring'], s.turn, at, s.ringHeight);
    if (t < 1.05) return;
    // Light catching the stone as it turns.
    final gem = at - Offset(0, s.ringHeight * .395);
    for (final (i, o) in const [
      Offset(-26, -6),
      Offset(22, -16),
      Offset(6, 12),
      Offset(40, 6),
    ].indexed) {
      final f = pow(
        max(0, sin(s.turn * 2 * pi * 2 + i * 1.7 + s.time * .7)),
        7,
      ).toDouble();
      drawStar(
        c,
        gem + o * k,
        (22 + 7 * i % 3) * k * f,
        Colors.white,
        f,
        glow: true,
      );
    }
  }

  void _bodies(Canvas c) {
    for (final b in s.bodies) {
      if (b.wait <= 0) {
        final high = ((s.floor - b.r - b.at.dy) / (300 * s.k)).clamp(0.0, 1.0);
        drawShadow(
          c,
          Offset(b.at.dx, min(b.at.dy + b.r * .96, s.floor)),
          b.r * (1.7 - .5 * high),
          17 * s.k,
          .2 - .13 * high,
        );
      }
    }
    for (final b in s.bodies) {
      if (b.wait <= 0 && b != s.grabbed) _body(c, b);
    }
    if (s.grabbed != null) _body(c, s.grabbed!);
    for (final b in s.bodies) {
      if (b.wait <= 0 && b.help != null) _label(c, b);
    }
  }

  double _grow(Body b) {
    final t = ramp(b.pop, 0, .5);
    return 1 + sin(t * pi) * .16 * (1 - t * .5) + (b.held ? .07 : 0);
  }

  void _body(Canvas c, Body b, {Offset? at, double scale = 1}) {
    // The objects fill about two thirds of their picture.
    final h = b.help == null ? b.r * 2.25 : b.r * 2.85;
    final lifted = b.help != null && b.picked && s.step == Step.pick;
    drawObject(
      c,
      art[b.sprite],
      b.turn,
      at ?? b.at,
      h * scale * _grow(b) * (lifted ? 1.07 : 1),
      angle: b.angle,
    );
  }

  void _label(Canvas c, Body b) {
    final k = max(s.k, .8), on = b.picked;
    final t = TextPainter(
      text: TextSpan(
        text: on ? '✓ ${b.help!.label}' : b.help!.label,
        style: TextStyle(
          fontFamily: 'Inter',
          fontSize: 13.5 * k,
          fontWeight: FontWeight.w600,
          color: on ? Colors.white : C.ink,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final r = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: b.at + Offset(0, b.r * .74),
        width: t.width + 20 * k,
        height: 27 * k,
      ),
      Radius.circular(14 * k),
    );
    c.drawRRect(
      r.shift(Offset(0, 4 * k)),
      Paint()
        ..color = const Color(0x33402030)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * k),
    );
    c.drawRRect(r, Paint()..color = on ? C.accent : Colors.white);
    t.paint(c, r.center - Offset(t.width / 2, t.height / 2));
    t.dispose();
  }

  void _wrap(Canvas c) {
    final k = s.k, t = s.since;
    for (final b in s.bodies) {
      if (s.flight(b) == null) _body(c, b);
    }
    final rise = Curves.easeOutBack.transform(ramp(t, .15, .75));
    // The box gives a little each time something lands in it.
    final q = exp(-s.thump * 6) * sin(s.thump * 24) * (s.shut ? .075 : .035);
    final sx = 1 + q, sy = 1 - q;
    final hop = s.shut ? sin(ramp(s.sinceShut, .06, .5) * pi) * 26 * k : 0.0;
    final foot = s.boxAt + Offset(0, s.boxSize * .35);
    final base = s.boxAt + Offset(0, (1 - rise) * 560 * k - hop);
    drawShadow(
      c,
      foot + Offset(8 * k, -8 * k),
      262 * k * rise,
      40 * k,
      (.2 - hop * .002) * rise,
    );
    Offset seat(Offset o) => base + Offset(o.dx, o.dy);
    final sit = Offset(0, s.boxSize * .36 * (1 - sy));
    void part(String n, [Offset o = Offset.zero, double a = 0]) => drawObject(
      c,
      art[n],
      0,
      seat(sit + o),
      s.boxSize,
      sx: sx,
      sy: sy,
      angle: a,
    );

    part('boxin');
    void things(bool inside) {
      for (final b in s.bodies) {
        final f = s.flight(b);
        if (f == null || f.$3 != inside) continue;
        if (s.shut && inside) continue;
        _body(c, b, at: f.$1, scale: f.$2);
      }
    }

    things(true);
    part('boxfront');
    things(false);
    if (s.lidReady || s.shut) {
      final arrive = s.shut
          ? 1.0
          : Curves.easeOutCubic.transform(ramp(t, _lidFrom, _lidFrom + .6));
      final bob = s.pullingLid || s.shut ? 0.0 : sin(s.time * 2.4) * 6 * k;
      final up = (1 - s.lid) * s.lidDrop + (1 - arrive) * 560 * k + bob;
      part(
        'lid',
        Offset(0, -up),
        (1 - s.lid).clamp(0, 1) * -.07 +
            (s.shut ? 0 : sin(s.time * 1.7) * .012),
      );
      if (!s.shut && arrive == 1 && !s.pullingLid) _hint(c);
    }
  }

  double get _lidFrom => .75 + (s.picked + 1) * .17 + 1.0;

  void _hint(Canvas c) {
    final k = s.k, t = (s.time % 1.6) / 1.6;
    final p = Paint()
      ..color = C.accent.withValues(alpha: sin(t * pi))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4 * k
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final x in [-1.0, 1.0]) {
      final o = s.boxAt + Offset(x * 168 * k, (-150 + 34 * t) * k);
      c.drawPath(
        Path()
          ..moveTo(o.dx - 10 * k, o.dy)
          ..lineTo(o.dx, o.dy + 9 * k)
          ..lineTo(o.dx + 10 * k, o.dy),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(ScenePainter o) => o.s != s;

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (_) => [
        if (s.step == Step.pick)
          for (final b in s.bodies)
            if (b.help != null)
              CustomPainterSemantics(
                rect: Rect.fromCircle(center: b.at, radius: b.r),
                properties: SemanticsProperties(
                  label: b.help!.label,
                  button: true,
                  selected: b.picked,
                  textDirection: TextDirection.ltr,
                  onTap: () => s.toggle(b),
                ),
              ),
        if (s.step == Step.wrap && !s.shut)
          CustomPainterSemantics(
            rect: Rect.fromCenter(
              center: s.boxAt,
              width: s.boxSize * .7,
              height: s.boxSize,
            ),
            properties: SemanticsProperties(
              label: 'Close the lid',
              button: true,
              textDirection: TextDirection.ltr,
              onTap: s.close,
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(ScenePainter o) => true;
}
