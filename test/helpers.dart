import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart' hide Step;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shagun/core/sprites.dart';
import 'package:shagun/core/store.dart';
import 'package:shagun/features/scene.dart';
import 'package:shagun/features/scene_painter.dart';
import 'package:shagun/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

late Sprites art;

Future<void> go(WidgetTester t, double seconds) async {
  for (var i = 0; i < seconds * 60; i++) {
    await t.pump(const Duration(microseconds: 16667));
  }
}

/// Saves what is on screen when SHOTS names a folder.
Future<void> shot(WidgetTester t, String name) async {
  final dir = Platform.environment['SHOTS'];
  if (dir == null) return;
  final box = t.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey('shot')),
  );
  await t.runAsync(() async {
    final i = await box.toImage();
    final b = await i.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(b!.buffer.asUint8List());
  });
}

Future<void> loadArt() async => art = await Sprites.load();

/// The app with [picks] saved, or fresh.
Future<Widget> app([List<String>? picks]) async {
  SharedPreferences.setMockInitialValues({'picks': ?picks});
  return RepaintBoundary(
    key: const ValueKey('shot'),
    child: ShagunApp(
      art: Future.value(art),
      store: Store(await SharedPreferences.getInstance()),
    ),
  );
}

Scene scene(WidgetTester t) =>
    (t
                .widgetList<CustomPaint>(find.byType(CustomPaint))
                .firstWhere((w) => w.painter is ScenePainter)
                .painter!
            as ScenePainter)
        .s;
