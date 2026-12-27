import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'sprites.dart';

final _soft = Paint()..filterQuality = FilterQuality.medium;

/// Draws a 3D object as if its full square picture were [height] tall.
void drawObject(
  Canvas c,
  Turntable art,
  double turn,
  Offset at,
  double height, {
  double angle = 0,
  double sx = 1,
  double sy = 1,
  double alpha = 1,
}) {
  final i = art.at(turn);
  final h = art.tall(height), w = h * i.width / i.height;
  c.save();
  c.translate(at.dx, at.dy);
  if (angle != 0) c.rotate(angle);
  c.scale(sx, sy);
  c.drawImageRect(
    i,
    Rect.fromLTWH(0, 0, i.width + 0, i.height + 0),
    Rect.fromCenter(center: Offset.zero, width: w, height: h),
    alpha >= 1
        ? _soft
        : (Paint()
            ..filterQuality = FilterQuality.medium
            ..color = Colors.white.withValues(alpha: alpha)),
  );
  c.restore();
}

void drawShadow(Canvas c, Offset at, double w, double h, double a) =>
    c.drawOval(
      Rect.fromCenter(center: at, width: w, height: h),
      Paint()
        ..color = const Color(0xFF3A2430).withValues(alpha: a)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, h * .42),
    );

/// The light every screen shares, brightest round [center].
void drawBackdrop(Canvas c, Size size, Offset center) => c.drawRect(
  Offset.zero & size,
  Paint()
    ..shader = ui.Gradient.radial(
      center,
      size.height * .62,
      const [Color(0xFFFFFFFF), Color(0xFFF4F3F6), Color(0xFFE6E5EA)],
      const [0, .55, 1],
    ),
);

void drawStar(
  Canvas c,
  Offset o,
  double r,
  Color color,
  double a, {
  bool glow = false,
}) {
  if (r < .5) return;
  if (glow) {
    c.drawCircle(
      o,
      r * .5,
      Paint()
        ..color = Colors.white.withValues(alpha: a * .8)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * .35),
    );
  }
  final p = Path()..moveTo(o.dx, o.dy - r);
  for (var i = 1; i <= 4; i++) {
    final e = -pi / 2 + i * pi / 2;
    p.quadraticBezierTo(o.dx, o.dy, o.dx + cos(e) * r, o.dy + sin(e) * r);
  }
  c.drawPath(p, Paint()..color = color.withValues(alpha: a));
}

/// Sparks and petals.
class Bit {
  Bit(this.at, this.v, this.color, this.size, this.life, {this.star = false});
  Offset at, v;
  final Color color;
  final double size, life;
  final bool star;
  double age = 0, angle = 0;
}

const petals = [
  Color(0xFFE5246E),
  Color(0xFFF0B13C),
  Color(0xFFFF8A1F),
  Color(0xFF12A06F),
  Color(0xFFFFB3CD),
];

void moveBits(List<Bit> bits, double dt) {
  for (final p in bits) {
    p.age += dt;
    p.v = p.v * exp(-1.6 * dt) + Offset(0, (p.star ? 60 : 520) * dt);
    p.at += p.v * dt;
    p.angle += dt * (3 + p.size * .2);
  }
  bits.removeWhere((p) => p.age > p.life);
}

void drawBits(Canvas c, List<Bit> bits) {
  for (final p in bits) {
    final t = p.age / p.life, a = 1 - ((t - .6) / .4).clamp(0.0, 1.0);
    if (p.star) {
      drawStar(c, p.at, p.size * (1 - t * .6), p.color, a);
      continue;
    }
    c.save();
    c.translate(p.at.dx, p.at.dy);
    c.rotate(p.angle);
    c.scale(1, .35 + .65 * cos(p.angle * 1.7).abs());
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: p.size * 1.5, height: p.size),
      Paint()..color = p.color.withValues(alpha: a),
    );
    c.restore();
  }
}

/// A white tick in a pink disc.
void drawTick(Canvas c, Offset o, double r) {
  c.drawCircle(o, r + 2, Paint()..color = Colors.white);
  c.drawCircle(o, r, Paint()..color = const Color(0xFFD6185F));
  c.drawPath(
    Path()
      ..moveTo(o.dx - r * .42, o.dy + r * .02)
      ..lineTo(o.dx - r * .1, o.dy + r * .34)
      ..lineTo(o.dx + r * .44, o.dy - r * .3),
    Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * .24
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round,
  );
}
