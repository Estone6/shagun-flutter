import 'package:flutter/material.dart';
import '../core/buttons.dart';
import '../core/help.dart';
import '../core/theme.dart';
import 'pager.dart';

/// Small: the price and one button. Pulled up: everyone you can book.
class PeopleSheet extends StatelessWidget {
  const PeopleSheet(
    this.s, {
    super.key,
    required this.date,
    required this.low,
    required this.onBook,
  });
  final Pager s;
  final String date;

  /// Space kept free at the foot of the screen.
  final double low;
  final void Function(int who) onBook;

  static double shutHeight(double text, double k) =>
      20 + 48 * text + 18 * k + 58;
  static double openHeight(double text) => 20 + 48 * text + 10 + 3 * _row(text);
  static double _row(double text) => 72 * (1 + (text - 1) * .6);

  @override
  Widget build(BuildContext context) {
    final h = s.now, who = s.booked[h];
    final text = MediaQuery.textScalerOf(context).scale(1);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v < -80 && !s.sheetOpen) s.openSheet(true);
        if (v > 80 && s.sheetOpen) s.openSheet(false);
      },
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
          boxShadow: [
            BoxShadow(
              color: Color(0x14301828),
              blurRadius: 30,
              offset: Offset(0, -8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: 20,
              left: 24,
              right: 24,
              height: 48 * text,
              child: AnimatedSwitcher(
                duration: Duration(milliseconds: calm(context) ? 1 : 220),
                child: s.sheetOpen
                    ? _Heading(
                        key: ValueKey('open ${h.name}'),
                        '${h.people.length} ${h.who}',
                        'Free on $date',
                        onClose: () => s.openSheet(false),
                      )
                    : who == null
                    ? _Facts(key: ValueKey(h), h)
                    : _Heading(
                        key: ValueKey('booked ${h.name}'),
                        h.people[who].name,
                        'Booked for ${rupees(h.people[who].price)}',
                      ),
              ),
            ),
            if (s.sheet < .98)
              Positioned(
                left: 24,
                right: 24,
                bottom: low,
                child: IgnorePointer(
                  ignoring: s.sheetOpen,
                  child: Opacity(
                    opacity: (1 - s.sheet * 2.2).clamp(0, 1),
                    child: GoButton(
                      who == null
                          ? 'See ${h.people.length} ${h.who}'
                          : 'Change',
                      on: true,
                      quiet: who != null,
                      quietColor: C.page,
                      onTap: () => s.openSheet(true),
                    ),
                  ),
                ),
              ),
            if (s.sheet > .02)
              for (final (i, p) in h.people.indexed)
                Positioned(
                  top: 20 + 48 * text + 10 + i * _row(text),
                  left: 24,
                  right: 24,
                  height: _row(text),
                  child: IgnorePointer(
                    ignoring: !s.sheetOpen,
                    child: Builder(
                      builder: (_) {
                        final t = ramp(s.sheet, .25 + i * .15, .65 + i * .15);
                        return Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 24 * (1 - t)),
                            child: _Row(
                              p,
                              tint: h.tint,
                              line: i > 0,
                              on: who == i,
                              onTap: () => onBook(i),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts(this.h, {super.key});
  final Help h;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (big, small) in [
        (rupees(h.cheapest), 'Starts at'),
        ('${h.best}', 'Top rating'),
        ('${h.people.length}', 'Free that day'),
      ])
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(big, style: T.heading.copyWith(fontSize: 20)),
                Text(small, style: T.small),
              ],
            ),
          ),
        ),
    ],
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.note, {super.key, this.onClose});
  final String title, note;
  final VoidCallback? onClose;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: T.heading.copyWith(fontSize: 20)),
              Text(note, style: T.small),
            ],
          ),
        ),
      ),
      if (onClose != null)
        Press(
          label: 'Close',
          onTap: onClose,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: DecoratedBox(
              decoration: BoxDecoration(color: C.page, shape: BoxShape.circle),
              child: Icon(Icons.close_rounded, size: 21, color: C.ink),
            ),
          ),
        ),
    ],
  );
}

class _Row extends StatelessWidget {
  const _Row(
    this.p, {
    required this.tint,
    required this.line,
    required this.on,
    required this.onTap,
  });
  final Person p;
  final Color tint;
  final bool line, on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      border: line
          ? const Border(top: BorderSide(color: Color(0xFFEDEBF0)))
          : null,
    ),
    child: Row(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: tint,
          child: Text(p.name[0], style: T.heading),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(p.name, style: T.strong),
                Text('${rupees(p.price)}, rated ${p.rating}', style: T.small),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Press(
          label: on ? 'Cancel ${p.name}' : 'Book ${p.name}',
          onTap: onTap,
          child: Container(
            height: 44,
            constraints: const BoxConstraints(minWidth: 84),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: on ? C.page : C.accent,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Text(
              on ? 'Cancel' : 'Book',
              style: T.strong.copyWith(color: on ? C.ink : Colors.white),
            ),
          ),
        ),
      ],
    ),
  );
}
