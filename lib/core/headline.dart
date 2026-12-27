import 'package:flutter/material.dart';
import 'theme.dart';

/// Two lines that slide up one after the other.
class Headline extends StatelessWidget {
  const Headline(this.words, this.k);
  final (String, String, String) words;
  final double k;
  @override
  Widget build(BuildContext context) {
    final (a, b, note) = words;
    Widget line(String s, TextStyle style, double from) => ClipRect(
      child: TweenAnimationBuilder(
        key: ValueKey(s),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: calm(context) ? 1 : 760),
        builder: (_, t, child) {
          final e = Curves.easeOutCubic.transform(ramp(t, from, from + .6));
          return Opacity(
            opacity: e,
            child: Transform.translate(
              offset: Offset(0, 34 * (1 - e)),
              child: child,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Text(s, style: style, maxLines: 1),
        ),
      ),
    );
    final title = T.title.copyWith(fontSize: 41 * k);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FittedBox(fit: BoxFit.scaleDown, child: line(a, title, 0)),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: line(b, title.copyWith(color: C.accent), .15),
        ),
        SizedBox(height: 4 * k),
        FittedBox(fit: BoxFit.scaleDown, child: line(note, T.body, .4)),
      ],
    );
  }
}
