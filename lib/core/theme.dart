import 'package:flutter/material.dart';

/// Change these and the whole app follows.
abstract final class C {
  static const ink = Color(0xFF1D1A20);
  static const grey = Color(0xFF66616B);
  static const accent = Color(0xFFD6185F);
  static const page = Color(0xFFF1F1F4);
}

abstract final class T {
  static const title = TextStyle(
    fontFamily: 'Bricolage',
    fontSize: 40,
    height: 1.04,
    letterSpacing: -1.3,
    fontWeight: FontWeight.w700,
    color: C.ink,
  );
  static const heading = TextStyle(
    fontFamily: 'Bricolage',
    fontSize: 18,
    height: 1.2,
    letterSpacing: -.1,
    fontWeight: FontWeight.w600,
    color: C.ink,
  );
  static const body = TextStyle(fontSize: 16, height: 1.4, color: C.grey);
  static const small = TextStyle(fontSize: 14, height: 1.4, color: C.grey);
  static const strong = TextStyle(
    fontSize: 16,
    height: 1.35,
    fontWeight: FontWeight.w600,
    color: C.ink,
  );
}

ThemeData appTheme() => ThemeData(
  fontFamily: 'Inter',
  scaffoldBackgroundColor: C.page,
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  colorScheme: ColorScheme.fromSeed(seedColor: C.accent, primary: C.accent),
);

/// True when the phone asks for less motion.
bool calm(BuildContext c) => MediaQuery.disableAnimationsOf(c);

double ramp(double t, double a, double b) =>
    ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();
