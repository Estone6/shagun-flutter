import 'package:flutter/material.dart' hide Step;
import 'package:flutter_test/flutter_test.dart';
import 'package:shagun/core/help.dart';
import 'package:shagun/features/scene.dart';
import 'helpers.dart';

void main() {
  setUpAll(loadArt);

  for (final (name, size, scale) in [
    ('small', const Size(320, 568), 1.0),
    ('se', const Size(375, 667), 1.4),
    ('phone', const Size(402, 874), 1.0),
    ('tablet', const Size(820, 1180), 1.0),
  ]) {
    testWidgets('ring, pick, wrap on $name', (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(await app());
      await go(t, 2);
      final s = scene(t);
      await shot(t, '${name}_1');

      // A flick spins it the way you push.
      s.speed = 0;
      await t.flingFrom(s.ringAt, const Offset(-120, 0), 1200);
      await go(t, .1);
      expect(s.speed, lessThan(-.5));

      await t.tap(find.text('Let’s plan it'));
      await go(t, 5);
      for (final b in s.bodies) {
        expect(b.at.dx, inInclusiveRange(b.r, size.width - b.r));
        expect(b.at.dy, lessThanOrEqualTo(s.floor - b.r + 1));
      }
      final before = [for (final b in s.bodies) b.at];
      await go(t, .5);
      for (final (i, b) in s.bodies.indexed) {
        expect(
          (b.at - before[i]).distance,
          lessThan(12),
          reason: '${b.sprite} settles',
        );
      }
      await shot(t, '${name}_2');

      // Nothing picked: the button waits.
      await t.tap(find.text('Pick at least one'), warnIfMissed: false);
      expect(s.step, Step.pick);
      for (final h in [Help.mehndi, Help.photos, Help.jewellery]) {
        await t.tapAt(s.bodies.firstWhere((b) => b.help == h).at);
        await go(t, .6);
      }
      expect(s.picked, 3);

      await t.tap(find.text('Wrap all 3 up'));
      await go(t, 4);
      expect(s.lidReady, isTrue);
      await shot(t, '${name}_3');

      // A small pull lets go again, a long one shuts it.
      await t.timedDragFrom(
        s.boxAt - Offset(0, s.lidDrop),
        Offset(0, s.lidDrop * .4),
        const Duration(milliseconds: 200),
      );
      await go(t, 1.5);
      expect(s.shut, isFalse);
      expect(s.lid, lessThan(.05));
      await t.timedDragFrom(
        s.boxAt - Offset(0, s.lidDrop),
        Offset(0, s.lidDrop * 1.2),
        const Duration(milliseconds: 400),
      );
      await go(t, 1);
      expect(s.shut, isTrue);
      await shot(t, '${name}_4');
      expect(find.text('Open my wedding'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('going back keeps your picks and brings everything back', (
    t,
  ) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(await app());
    await go(t, 2);
    final s = scene(t);
    await t.tap(find.text('Let’s plan it'));
    await go(t, 4);
    await t.tapAt(s.bodies.firstWhere((b) => b.help == Help.music).at);
    await go(t, .5);
    await t.tap(find.text('Wrap it up'));
    await go(t, 3);
    await t.tap(find.bySemanticsLabel('Back'));
    await go(t, 4);
    expect(s.step, Step.pick);
    expect(s.picked, 1);
    expect(s.bodies.length, 7);
    for (final b in s.bodies) {
      expect(b.at.dy, inInclusiveRange(0, s.floor));
    }
  });

  testWidgets('a thrown object flies, lands and is not picked', (t) async {
    t.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(await app());
    await go(t, 2);
    final s = scene(t);
    await t.tap(find.text('Let’s plan it'));
    await go(t, 5);
    final b = s.bodies.firstWhere((b) => b.help == Help.jewellery);
    final from = b.at;
    await t.timedDragFrom(
      from,
      const Offset(-60, -150),
      const Duration(milliseconds: 150),
    );
    final let = b.at.dy;
    expect(let, lessThan(from.dy - 100));
    await go(t, .1);
    expect(b.at.dy, lessThan(let), reason: 'keeps going up');
    await go(t, 5);
    expect(b.at.dy, greaterThan(let), reason: 'comes down');
    expect(b.picked, isFalse);
  });
}
