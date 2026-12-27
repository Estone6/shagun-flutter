import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shagun/core/help.dart';
import 'package:shagun/features/pager.dart';
import 'package:shagun/features/home_painter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'helpers.dart';

Pager home(WidgetTester t) =>
    (t
                .widgetList<CustomPaint>(find.byType(CustomPaint))
                .firstWhere((w) => w.painter is HomePainter)
                .painter!
            as HomePainter)
        .s;

void size(WidgetTester t, Size s) {
  t.view
    ..physicalSize = s
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

void main() {
  setUpAll(loadArt);

  testWidgets('the box opens into home', (t) async {
    size(t, const Size(402, 874));
    await t.pumpWidget(await app());
    await go(t, 2);
    await t.tap(find.text('Let’s plan it'));
    await go(t, 4);
    final s = scene(t);
    await t.tapAt(s.bodies.firstWhere((b) => b.help == Help.photos).at);
    await go(t, .5);
    await t.tap(find.text('Wrap it up'));
    await go(t, 4);
    await t.tap(find.text('Close it for me'));
    await go(t, 1);
    await t.tap(find.text('Open my wedding'));
    await go(t, .1);
    for (var i = 0; i < 12; i++) {
      await go(t, .15);
      await shot(t, 'open_${'$i'.padLeft(2, '0')}');
    }
    await go(t, 2);
    expect(home(t).now, Help.photos);
    expect(home(t).picked, {Help.photos});
    expect(find.text('0 of 1 booked'), findsOneWidget);
    expect(find.text('See 3 photographers'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final (name, s, scale) in [
    ('small', const Size(320, 568), 1.0),
    ('se', const Size(375, 667), 1.4),
    ('phone', const Size(402, 874), 1.0),
    ('tablet', const Size(820, 1180), 1.0),
  ]) {
    testWidgets('spin, add and remember on $name', (t) async {
      size(t, s);
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpWidget(await app(['mehndi', 'music']));
      await go(t, 2);
      final h = home(t);
      expect(h.now, Help.mehndi);
      expect(find.text('48 days to go'), findsOneWidget);
      await shot(t, 'home_${name}_1');

      // The object never touches the title or the sheet.
      expect(h.foot.dy, lessThan(h.roomShut));
      expect(h.foot.dy - h.tall, greaterThan(h.roomTop - 1));

      // Half way through a swipe, then on to your second pick.
      final g = await t.startGesture(h.foot - Offset(0, h.tall / 2));
      for (var i = 0; i < 20; i++) {
        await g.moveBy(Offset(-s.width * .025, 0));
        await t.pump(const Duration(milliseconds: 16));
      }
      await shot(t, 'home_${name}_2');
      await g.up();
      await go(t, 1.5);
      expect(h.now, Help.music);
      expect((h.pos - h.target).abs(), lessThan(.01), reason: 'settles');

      // The first page does not run off the edge.
      await t.tap(find.bySemanticsLabel('Mehndi').first);
      await go(t, 1.2);
      await t.flingFrom(
        h.foot - Offset(0, h.tall / 2),
        Offset(s.width * .5, 0),
        1500,
      );
      await go(t, 1.5);
      expect(h.now, Help.mehndi);

      // See everyone, book the second one.
      await t.tap(find.text('See 3 artists'));
      await go(t, 1);
      expect(h.foot.dy - h.tall, greaterThan(h.roomTop - 30));
      await shot(t, 'home_${name}_3');
      await t.tap(find.bySemanticsLabel('Book Noor Mehndi Art'));
      await go(t, .35);
      await shot(t, 'home_${name}_4');
      await go(t, 1.2);
      expect(find.text('1 of 2 booked'), findsOneWidget);
      expect(find.text('Booked for ₹6,500'), findsOneWidget);
      await shot(t, 'home_${name}_5');
      final p = await SharedPreferences.getInstance();
      expect(p.getInt('booked_mehndi'), 1);

      // And cancel again.
      await t.tap(find.text('Change'));
      await go(t, 1);
      await t.tap(find.text('Cancel'));
      await go(t, .5);
      expect(find.text('0 of 2 booked'), findsOneWidget);
      expect(p.getInt('booked_mehndi'), isNull);
      await t.tap(find.bySemanticsLabel('Close'));
      await go(t, 1);

      // The heart takes it off your list.
      await t.tap(find.bySemanticsLabel('Remove from my list'));
      await go(t, .4);
      expect(p.getStringList('picks'), ['music']);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('start over goes back to the ring', (t) async {
    size(t, const Size(402, 874));
    await t.pumpWidget(await app(['mehndi']));
    await go(t, 1);
    await t.tap(find.bySemanticsLabel('Start over'));
    await go(t, 2);
    expect(find.text('They said yes.'), findsOneWidget);
  });

  testWidgets('the button works at any moment of a swipe', (t) async {
    size(t, const Size(402, 874));
    for (final wait in [0, 1, 2, 4, 6, 9, 12, 24, 40]) {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(await app(['dinner']));
      await go(t, 1);
      final h = home(t);
      await t.timedDragFrom(
        h.foot - Offset(0, h.tall / 2),
        const Offset(-200, 0),
        const Duration(milliseconds: 200),
      );
      for (var i = 0; i < wait; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      // Pressed for a tenth of a second, like a real finger.
      final g = await t.startGesture(const Offset(200, 829));
      for (var i = 0; i < 6; i++) {
        await t.pump(const Duration(milliseconds: 16));
      }
      await g.up();
      await go(t, 1);
      expect(h.sheetOpen, isTrue, reason: '$wait frames after');
      expect(h.now, Help.mehndi);
    }
  });
}
