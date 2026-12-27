import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import '../core/draw.dart';
import '../core/sprites.dart';
import '../core/theme.dart';
import 'pager.dart';

class HomePainter extends CustomPainter {
  HomePainter(this.s, this.art) : super(repaint: s);
  final Pager s;
  final Sprites art;

  @override
  void paint(Canvas c, Size size) {
    final t = s.time;
    drawBackdrop(c, size, Offset(size.width / 2, s.floor - 190 * s.k));
    _tint(c, size);
    if (t < 1.6) _box(c);
    for (var i = 0; i < s.pages.length; i++) {
      final d = i - s.pos;
      if (d.abs() < 1.2 && (t > Pager.landing || i == s.target)) {
        if (t >= Pager.opened + .12) _object(c, i, d);
      }
    }
    drawBits(c, s.bits);
  }

  /// Each service has its own soft colour; they blend as you swipe.
  void _tint(Canvas c, Size size) {
    final p = s.pos.clamp(0.0, s.pages.length - 1.0), a = p.floor();
    final b = min(a + 1, s.pages.length - 1);
    final tint = Color.lerp(s.pages[a].tint, s.pages[b].tint, p - a)!;
    final show = ramp(s.time, .6, 1.4);
    if (show == 0) return;
    final mid = Offset(size.width / 2, s.foot.dy - s.tall * .5);
    c.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = ui.Gradient.radial(
          mid,
          size.height * .6,
          [
            Color.lerp(tint, Colors.white, .8)!.withValues(alpha: show),
            tint.withValues(alpha: show),
          ],
          const [.05, 1],
        ),
    );
  }

  void _object(Canvas c, int i, double d) {
    final h = s.pages[i];
    final small = art[h.sprite], big = art['${h.sprite}_big'];

    // Out of the gift box, up and down onto the page.
    final fly = ramp(s.time, Pager.opened + .1, Pager.landing);
    final e = Curves.easeInOutSine.transform(fly);
    final since = s.time - Pager.landing;
    final first = since > 0 && since < .7
        ? exp(-since * 6) * cos(since * 21) * .12
        : 0.0;

    // A tap makes it jump and turn once.
    final j = ramp(s.hop, 0, .62), jump = sin(j * pi), after = s.hop - .62;
    final land = after > 0 && after < .6
        ? exp(-after * 8) * cos(after * 24) * .09
        : 0.0;
    final q = first + land;

    final away = d.abs().clamp(0.0, 1.0);
    final tall = s.tall * (1 - .3 * away) * (.25 + .75 * e);
    final full = tall / small.info.reach;
    final ground = s.foot + Offset(d * s.size.width * .98, 0);
    final arc = sin(away * pi) * s.tall * .16;
    // Breathes a little while it waits.
    final idle = (1 + sin(s.time * 1.9)) * 3.5 * s.k * (1 - away) * e;
    final from = s.boxAt + Offset(0, 40 * s.k);
    final at =
        Offset.lerp(from, ground, e)! -
        Offset(0, 4 * fly * (1 - fly) * 210 * s.k + arc + jump * s.leap + idle);

    final up = (jump * .5 + arc / s.tall + idle / 60).clamp(0.0, 1.0);
    if (fly > .75) {
      drawShadow(
        c,
        ground,
        tall * (.72 - .25 * up),
        tall * .11,
        .26 * (1 - up * .8) * ramp(fly, .75, 1),
      );
    }
    final spin = s.hop < .8
        ? Curves.easeOutCubic.transform(ramp(s.hop, 0, .8))
        : 0.0;
    final turn = -d * .5 + spin + (1 - e) * 1.5;
    final off = (turn - turn.roundToDouble()).abs();
    final still = off < .016;
    drawObject(
      c,
      still ? big : small,
      still ? 0 : turn,
      at - Offset(0, full * small.info.foot * (1 - q)),
      full,
      angle: d * .28,
      sx: 1 + q,
      sy: 1 - q,
    );
  }

  void _box(Canvas c) {
    final k = s.k, t = s.time;
    final shake = t < .5 ? sin(t * 46) * ramp(t, 0, .45) * .022 : 0.0;
    final gone = Curves.easeInBack.transform(ramp(t, .75, 1.45));
    final at = s.boxAt + Offset(0, gone * 620 * k);
    final up = Curves.easeOutCubic.transform(ramp(t, .5, 1.25));
    final squash = sin(ramp(t, .2, .62) * pi) * .07;
    final sit = Offset(0, s.boxSize * .36 * squash);
    void part(String n, Offset o, double a) => drawObject(
      c,
      art[n],
      0,
      at + sit + o,
      s.boxSize,
      angle: a,
      sx: 1 + squash,
      sy: 1 - squash,
    );
    drawShadow(
      c,
      s.boxAt + Offset(8 * k, s.boxSize * .35 - 8 * k),
      262 * k,
      40 * k,
      .2 * (1 - gone.clamp(0, 1)),
    );
    part('boxin', Offset.zero, shake);
    if (t < .85 && t >= Pager.opened) _object(c, s.target, 0);
    part('boxfront', Offset.zero, shake);
    if (up < 1) {
      part(
        'lid',
        Offset(up * 190 * k, -up * 900 * k - gone * 620 * k),
        shake + up * 1.5,
      );
    }
  }

  @override
  bool shouldRepaint(HomePainter o) => o.s != s;

  @override
  SemanticsBuilderCallback get semanticsBuilder =>
      (_) => [
        CustomPainterSemantics(
          rect: Rect.fromCenter(
            center: s.foot - Offset(0, s.tall / 2),
            width: s.tall,
            height: s.tall,
          ),
          properties: SemanticsProperties(
            label: '${s.now.label} picture',
            image: true,
            textDirection: TextDirection.ltr,
          ),
        ),
      ];

  @override
  bool shouldRebuildSemantics(HomePainter o) => true;
}
