import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../core/draw.dart';
import '../core/help.dart';
import '../core/theme.dart';

/// Something with weight. The ring has no [help].
class Body {
  Body(this.sprite, this.r, {this.help});
  final String sprite;
  final Help? help;
  final double r;
  Offset at = Offset.zero, v = Offset.zero;
  double angle = 0, spin = 0;

  /// How far round the 3D turntable, and how fast.
  double turn = 0, turning = 0;
  double wait = 0, pop = 9;
  bool held = false, picked = false;
}

enum Step { ring, pick, wrap }

/// The whole onboarding is one scene with gravity in it.
class Scene extends ChangeNotifier {
  Scene([int seed = 7]) : _rnd = Random(seed);
  final Random _rnd;
  Size size = Size.zero;
  double k = 1, top = 0, floor = 0;
  Step step = Step.ring;
  double time = 0, since = 0;

  /// The big ring.
  double turn = 0, speed = 5;
  bool holding = false;
  double _tick = 0;

  final bodies = <Body>[];
  final bits = <Bit>[];
  Body? grabbed;

  /// 0 is up in the air, 1 is shut.
  double lid = 0;
  bool pullingLid = false, shut = false;
  double thump = 9, sinceShut = 0;

  void layout(Size s, EdgeInsets pad) {
    size = s;
    k = (s.height / 874).clamp(.66, 1.12).toDouble();
    top = pad.top;
    floor = s.height - max(pad.bottom, 16) - 58 - 30 * k;
  }

  Offset get ringAt => Offset(size.width / 2, floor - 200 * k);

  /// Room between an object and the side of the screen.
  double get edge => 7 * k;
  double get ringHeight => 390 * k;
  Offset get boxAt => Offset(size.width / 2, floor - 146 * k);
  double get boxSize => 384 * k;
  int get picked => bodies.where((b) => b.help != null && b.picked).length;
  bool get lidReady => step == Step.wrap && since > _landed + .45;
  double get _landed => .75 + (picked + 1) * .17 + .55;

  void go(Step s) {
    step = s;
    since = 0;
    grabbed = null;
    if (s == Step.ring) {
      bodies.clear();
      speed = 5;
    }
    if (s == Step.pick) bodies.isEmpty ? _rain() : _again();
    if (s == Step.wrap) {
      lid = 0;
      shut = false;
      pullingLid = false;
      _flights.clear();
      final order = [
        for (final b in bodies)
          if (b.picked) b,
      ];
      for (final (i, b) in order.indexed) {
        _flights[b] = (b.at, .75 + i * .17);
      }
    }
    notifyListeners();
  }

  void _rain() {
    final ring = Body('ring', 44 * k)
      ..picked = true
      ..at = ringAt
      ..v = Offset(0, -520 * k)
      ..turning = 2;
    bodies.add(ring);
    final w = size.width;
    for (final (i, h) in Help.values.indexed) {
      bodies.add(
        Body(h.sprite, min(70 * k, size.width * .166), help: h)
          ..at = Offset(
            w * (.22 + .28 * (i % 3)) + _rnd.nextDouble() * 12,
            -90 * k,
          )
          ..v = Offset((_rnd.nextDouble() - .5) * 160, 0)
          ..angle = (_rnd.nextDouble() - .5) * 1.6
          ..turning = .8 + _rnd.nextDouble()
          ..wait = .12 + i * .13,
      );
    }
  }

  /// Back from the box: everything drops in once more, picks kept.
  void _again() {
    _flights.clear();
    for (final (i, b) in bodies.indexed) {
      b
        ..at = Offset(size.width * (.22 + .28 * (i % 3)), -90 * k)
        ..v = Offset.zero
        ..wait = i * .1
        ..turning = 1.2;
    }
  }

  final _flights = <Body, (Offset, double)>{};

  /// Where a body is on its way into the box, or null when it is not going.
  (Offset, double, bool)? flight(Body b) {
    final f = _flights[b];
    if (f == null) return null;
    final t = ramp(since, f.$2, f.$2 + .6);
    final i = _flights.keys.toList().indexOf(b);
    // They sit side by side and sink as the lid comes down.
    final end =
        boxAt +
        Offset(
              const [0.0, -44.0, 42.0, 4.0, -24.0, 26.0, 0.0][i % 7],
              (i.isOdd ? -30.0 : -14.0) + 70 * max(0, lid),
            ) *
            k;
    final p = Offset.lerp(f.$1, end, Curves.easeInOutSine.transform(t))!;
    final lift = 4 * t * (1 - t) * 230 * k;
    // After the top of the arc it goes in behind the front of the box.
    return (p - Offset(0, lift), 1 - .42 * t, t > .5);
  }

  void tick(double dt) {
    time += dt;
    since += dt;
    thump += dt;
    if (shut) sinceShut += dt;
    if (step == Step.ring) _ring(dt);
    if (step != Step.ring) {
      for (var i = 0; i < 4; i++) {
        _physics(dt / 4);
      }
    }
    for (final b in bodies) {
      b.pop += dt;
      b.turn += b.turning * dt;
      final rest = b.held ? .5 : 0.0;
      b.turning = rest + (b.turning - rest) * exp(-1.9 * dt);
      // Comes to rest with its good side to you.
      if (!b.held && b.turning.abs() < .35) {
        b.turn += (b.turn.roundToDouble() - b.turn) * (1 - exp(-3.2 * dt));
      }
    }
    if (step == Step.wrap) {
      for (final MapEntry(key: b, value: f) in _flights.entries) {
        final hit = f.$2 + .6;
        if (since >= hit && since - dt < hit) {
          thump = 0;
          HapticFeedback.lightImpact();
        }
        b.turning = max(b.turning, since > f.$2 ? 1.4 : 0);
      }
      if (!pullingLid && !shut && lid > 0) lid *= exp(-7 * dt);
    }
    moveBits(bits, dt);
    notifyListeners();
  }

  void _ring(double dt) {
    if (!holding) {
      final idle = speed < 0 ? -.13 : .13;
      speed = idle + (speed - idle) * exp(-1.25 * dt);
      turn += speed * dt;
    }
    _clicks();
    // A fast spin throws off sparks.
    if (speed.abs() > .9 && since > .5 && _rnd.nextDouble() < dt * 34) {
      final a = _rnd.nextDouble() * 2 * pi;
      bits.add(
        Bit(
          ringAt + Offset(cos(a) * 118, 40 + sin(a) * 118) * k,
          Offset(
            speed.sign * (90 + _rnd.nextDouble() * 160),
            -60 - _rnd.nextDouble() * 120,
          ),
          const Color(0xFFF0B13C),
          (5 + _rnd.nextDouble() * 8) * k,
          .7 + _rnd.nextDouble() * .4,
          star: true,
        ),
      );
    }
  }

  void _clicks() {
    if ((turn - _tick).abs() > .125) {
      _tick = turn;
      if (holding || speed.abs() > .5) HapticFeedback.selectionClick();
    }
  }

  void spinBy(double dx, double seconds) {
    final d = dx / (size.width * .62);
    turn += d;
    if (seconds > 0) speed = d / seconds;
    _clicks();
  }

  void _physics(double dt) {
    final leaving = step == Step.wrap;
    final live = [
      for (final b in bodies)
        if (!_flights.containsKey(b) || step == Step.pick) b,
    ];
    for (final b in live) {
      if (b.wait > 0) {
        b.wait -= dt;
        continue;
      }
      if (b.held) continue;
      b.v += Offset(0, 2300 * k * dt);
      b.v *= exp(-.35 * dt);
      b.at += b.v * dt;
      b.angle += b.spin * dt;
      // Heavy at the bottom, so they come to rest the right way up.
      b.spin += -sin(b.angle) * 60 * dt;
      b.spin *= exp(-3.4 * dt);
      if (b.at.dx < b.r + edge) {
        b.at = Offset(b.r + edge, b.at.dy);
        b.v = Offset(b.v.dx.abs() * .5, b.v.dy);
      } else if (b.at.dx > size.width - b.r - edge) {
        b.at = Offset(size.width - b.r - edge, b.at.dy);
        b.v = Offset(-b.v.dx.abs() * .5, b.v.dy);
      }
      // What you did not pick drops out of the picture.
      if (leaving) continue;
      if (b.at.dy > floor - b.r) {
        b.at = Offset(b.at.dx, floor - b.r);
        final hit = b.v.dy;
        if (hit > 420) HapticFeedback.lightImpact();
        b.v = Offset(b.v.dx * exp(-5 * dt), hit > 70 ? -hit * .36 : 0);
        b.spin += (b.v.dx / b.r - b.spin) * (1 - exp(-7 * dt));
      }
    }
    if (leaving) return;
    for (var i = 0; i < live.length; i++) {
      for (var j = i + 1; j < live.length; j++) {
        final a = live[i], b = live[j];
        if (a.wait > 0 || b.wait > 0) continue;
        final d = b.at - a.at, gap = a.r + b.r - d.distance;
        if (gap <= 0) continue;
        final n = d.distance < .01 ? const Offset(0, 1) : d / d.distance;
        final wa = a.held ? 0.0 : 1.0, wb = b.held ? 0.0 : 1.0;
        final w = wa + wb;
        if (w == 0) continue;
        a.at -= n * (gap * wa / w * .8);
        b.at += n * (gap * wb / w * .8);
        final rel = b.v - a.v, along = rel.dx * n.dx + rel.dy * n.dy;
        if (along >= 0) continue;
        final push = n * (-(along < -60 ? 1.3 : 1.0) * along / w);
        a.v -= push * wa;
        b.v += push * wb;
        final side = rel.dx * -n.dy + rel.dy * n.dx;
        a.spin += side * .0016 * wa;
        b.spin += side * .0016 * wb;
      }
    }
  }

  Body? bodyAt(Offset p) {
    Body? best;
    var near = double.infinity;
    for (final b in bodies) {
      final d = (b.at - p).distance;
      if (b.wait <= 0 && d < b.r * 1.15 && d < near) {
        best = b;
        near = d;
      }
    }
    return best;
  }

  void grab(Offset p) {
    grabbed = bodyAt(p)
      ?..held = true
      ..v = Offset.zero;
  }

  void drag(Offset p, Offset delta, double seconds) {
    final b = grabbed;
    if (b == null) return;
    b.at = Offset(
      p.dx.clamp(b.r + edge, size.width - b.r - edge).toDouble(),
      min(p.dy, floor - b.r),
    );
    b.turn += delta.dx / 260;
    if (seconds > 0) b.v = Offset.lerp(b.v, delta / seconds, .5)!;
  }

  void drop() {
    final b = grabbed;
    grabbed = null;
    if (b == null) return;
    b.held = false;
    final s = b.v.distance;
    if (s > 2400) b.v = b.v / s * 2400;
    b.spin = b.v.dx / b.r * .5;
  }

  void toggle(Body b) {
    b.pop = 0;
    b.turning = 2.4;
    if (b.help != null) b.picked = !b.picked;
    if (!b.held) b.v += Offset(0, -360 * k);
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  /// How far the lid travels, on screen.
  double get lidDrop => 146 * k;

  void pullLid(double dy) {
    if (!lidReady || shut) return;
    pullingLid = true;
    lid = (lid + dy / lidDrop).clamp(-.08, 1.0).toDouble();
    if (lid > .8) close();
  }

  void close() {
    if (shut || !lidReady) return;
    shut = true;
    pullingLid = false;
    lid = 1;
    thump = 0;
    sinceShut = 0;
    HapticFeedback.heavyImpact();
    for (var i = 0; i < 90; i++) {
      final a = -pi / 2 + (_rnd.nextDouble() - .5) * 2.5;
      final s = (320 + _rnd.nextDouble() * 760) * k;
      bits.add(
        Bit(
          boxAt + Offset((_rnd.nextDouble() - .5) * 190, -60) * k,
          Offset(cos(a), sin(a)) * s,
          petals[i % petals.length],
          (6 + _rnd.nextDouble() * 8) * k,
          1.8 + _rnd.nextDouble() * 1.4,
        ),
      );
    }
    notifyListeners();
  }
}
