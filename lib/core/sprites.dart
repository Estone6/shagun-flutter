import 'dart:ui' as ui;
import 'package:flutter/services.dart';
import 'frames.dart';

/// A 3D object, rendered from every side.
class Turntable {
  Turntable(this.images, this.info);
  final List<ui.Image> images;
  final Frames info;

  /// [turn] in full rounds of the frames.
  ui.Image at(double turn) =>
      images[((turn % 1) * images.length).round() % images.length];

  /// Frames are cropped; this is their height in a full picture of [height].
  double tall(double height) => height * images.first.height / info.full;
}

class Sprites {
  Sprites._(this._all);
  final Map<String, Turntable> _all;
  Turntable operator [](String name) => _all[name]!;

  static Future<Sprites> load() async {
    Future<ui.Image> one(String name, int i) async {
      final data = await rootBundle.load(
        'objects/${name}_${'$i'.padLeft(2, '0')}.webp',
      );
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      return (await codec.getNextFrame()).image;
    }

    final all = <String, Turntable>{};
    await Future.wait([
      for (final MapEntry(:key, :value) in frames.entries)
        Future.wait([
          for (var i = 0; i < value.count; i++) one(key, i),
        ]).then((f) => all[key] = Turntable(f, value)),
    ]);
    return Sprites._(all);
  }
}
