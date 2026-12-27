// Draws the app icon: tool/icon.sh
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() => testWidgets('icon', (t) async {
  await t.runAsync(() async {
    final codec = await ui.instantiateImageCodec(
      File('objects/ring_04.webp').readAsBytesSync(),
    );
    final ring = (await codec.getNextFrame()).image;
    final rec = ui.PictureRecorder();
    final c = Canvas(rec);
    const all = Rect.fromLTWH(0, 0, 1024, 1024);
    c.drawRect(
      all,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF2417F), Color(0xFFC20F50)],
        ).createShader(all),
    );
    final size = Size(ring.width.toDouble(), ring.height.toDouble());
    c.drawImageRect(
      ring,
      Offset.zero & size,
      Rect.fromCenter(
        center: const Offset(512, 512),
        width: 800 * size.aspectRatio,
        height: 800,
      ),
      Paint()..filterQuality = FilterQuality.high,
    );
    final d = await (await rec.endRecording().toImage(
      1024,
      1024,
    )).toByteData(format: ui.ImageByteFormat.png);
    File(
      Platform.environment['OUT']!,
    ).writeAsBytesSync(d!.buffer.asUint8List());
  });
});
