import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import '../core/draw.dart';
import '../core/help.dart';

/// One big object at a time. The finger moves [pos] from page to page.
class Pager extends ChangeNotifier {
  Pager(this.picked, this.booked, {bool intro = true})
    : time = intro ? 0 : 9,
      pages = [
        ...Help.values.where(picked.contains),
        ...Help.values.where((h) => !picked.contains(h)),
      ];

  /// What you asked for comes first.
  final List<Help> pages;
  final Set<Help> picked;

  /// Who you booked, by their place in the list.
  final Map<Help, int> booked;
  final _rnd = Random(3);

  Size size = Size.zero;
  double k = 1, floor = 0;

  /// The space the object has, between the title and the sheet.
  double roomTop = 0, roomShut = 0, roomOpen = 0;

  /// Seconds since the box started to open.
  double time;
  static const opened = .55, landing = 1.45;
  double pos = 0, speed = 0, hop = 9;
  int target = 0;
  bool holding = false;

  /// 0 is the small sheet, 1 shows everyone.
  double sheet = 0, _sheetSpeed = 0;
  bool sheetOpen = false;
  final bits = <Bit>[];
  bool _burst = false, _landed = false;

  void layout(Size s, EdgeInsets pad) {
    size = s;
    k = (s.height / 874).clamp(.66, 1.12).toDouble();
    floor = s.height - max(pad.bottom, 16) - 58 - 30 * k;
  }

  /// The same place the gift box stood in the onboarding.
  Offset get boxAt => Offset(size.width / 2, floor - 146 * k);
  double get boxSize => 384 * k;

  Help get now => pages[target];
  double get roomBottom => roomShut + (roomOpen - roomShut) * sheet;
  double get tall =>
      max(60, min((roomBottom - roomTop) * .84, min(size.width * .8, 400)));

  /// A jump stays clear of the title.
  double get leap =>
      (foot.dy - tall - roomTop).clamp(tall * .08, tall * .24).toDouble();
  Offset get foot =>
      Offset(size.width / 2, roomBottom - (roomBottom - roomTop) * .09);

  void tick(double dt) {
    time += dt;
    hop += dt;
    if (!holding) {
      speed += ((target - pos) * 90 - speed * 15) * dt;
      pos += speed * dt;
    }
    final want = sheetOpen ? 1.0 : 0.0;
    _sheetSpeed += ((want - sheet) * 210 - _sheetSpeed * 25) * dt;
    sheet += _sheetSpeed * dt;
    if (!_burst && time > opened && time < 5) {
      _burst = true;
      HapticFeedback.heavyImpact();
      petal(80, boxAt - Offset(0, 90 * k), 900);
    }
    if (!_landed && time > landing && time < 5) {
      _landed = true;
      HapticFeedback.mediumImpact();
    }
    moveBits(bits, dt);
    notifyListeners();
  }

  void petal(int n, Offset from, double power) {
    for (var i = 0; i < n; i++) {
      final a = -pi / 2 + (_rnd.nextDouble() - .5) * 2.5;
      bits.add(
        Bit(
          from,
          Offset(cos(a), sin(a)) * power * (.35 + .65 * _rnd.nextDouble()) * k,
          petals[i % petals.length],
          (6 + _rnd.nextDouble() * 8) * k,
          1.5 + _rnd.nextDouble(),
        ),
      );
    }
  }

  void drag(double dx, double seconds) {
    var d = -dx / (size.width * .8);
    // Pulls back at either end.
    if (pos + d < 0 || pos + d > pages.length - 1) d *= .3;
    pos += d;
    speed = speed * .4 + d / seconds * .6;
  }

  void release() {
    holding = false;
    speed = speed.clamp(-7, 7).toDouble();
    final to = speed.abs() > .8
        ? (speed > 0 ? pos.floor() + 1 : pos.ceil() - 1)
        : pos.round();
    show(to.clamp(0, pages.length - 1));
  }

  void show(int i) {
    if (i != target) HapticFeedback.selectionClick();
    target = i;
    notifyListeners();
  }

  void jump() {
    if (hop < .7) return;
    hop = 0;
    HapticFeedback.mediumImpact();
  }

  void openSheet(bool open) {
    sheetOpen = open;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void toggle(Help h) {
    picked.contains(h) ? picked.remove(h) : picked.add(h);
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void book(Help h, int who) {
    if (booked[h] == who) {
      booked.remove(h);
      HapticFeedback.selectionClick();
    } else {
      booked[h] = who;
      picked.add(h);
      sheetOpen = false;
      hop = 0;
      HapticFeedback.heavyImpact();
      petal(70, foot - Offset(0, tall * .5), 820);
    }
    notifyListeners();
  }
}
