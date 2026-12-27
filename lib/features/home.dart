import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../core/buttons.dart';
import '../core/draw.dart';
import '../core/help.dart';
import '../core/sprites.dart';
import '../core/theme.dart';
import 'home_painter.dart';
import 'pager.dart';
import 'people_sheet.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

/// Your wedding, one big thing at a time.
class Home extends StatefulWidget {
  const Home({
    super.key,
    required this.art,
    required this.picks,
    required this.booked,
    required this.wedding,
    required this.intro,
    required this.onChange,
    required this.onRestart,
  });
  final Sprites art;
  final Set<Help> picks;
  final Map<Help, int> booked;
  final DateTime wedding;

  /// Comes out of the gift box, right after the onboarding.
  final bool intro;
  final void Function(Set<Help> picks, Map<Help, int> booked) onChange;
  final VoidCallback onRestart;
  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {
  late final s = Pager(
    {...widget.picks},
    {...widget.booked},
    intro: widget.intro,
  );
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  Duration? _moved;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((now) {
      final dt = (now - _last).inMicroseconds / 1e6;
      _last = now;
      s.tick(dt.clamp(0, .034).toDouble());
    })..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    s.dispose();
    super.dispose();
  }

  void _drag(DragUpdateDetails d) {
    final now = d.sourceTimeStamp ?? Duration.zero;
    final gap = (now - (_moved ?? now)).inMicroseconds / 1e6;
    _moved = now;
    s.drag(d.delta.dx, gap.clamp(.006, .1).toDouble());
  }

  void _save() => widget.onChange(s.picked, s.booked);

  int get _days {
    final n = DateTime.now(), w = widget.wedding;
    return max(
      0,
      DateTime.utc(
        w.year,
        w.month,
        w.day,
      ).difference(DateTime.utc(n.year, n.month, n.day)).inDays,
    );
  }

  String _date(Help h) {
    final w = widget.wedding;
    final d = DateTime(w.year, w.month, w.day + h.day);
    return '${d.day} ${_months[d.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final text = MediaQuery.textScalerOf(context).scale(1);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          s.layout(box.biggest, pad);
          final k = s.k, low = max(pad.bottom, 16.0);
          final shut = PeopleSheet.shutHeight(text, k) + low;
          final open = PeopleSheet.openHeight(text) + low;
          final titleTop = pad.top + 8 + 44 + 14 * k + 50 + 16 * k;
          s
            ..roomTop = titleTop + 56 * k + 26 * text
            ..roomShut = box.maxHeight - shut
            ..roomOpen = box.maxHeight - open;
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onHorizontalDragStart: (_) {
                  _moved = null;
                  s
                    ..holding = true
                    ..speed = 0;
                },
                onHorizontalDragUpdate: _drag,
                onHorizontalDragEnd: (_) => s.release(),
                onHorizontalDragCancel: () {
                  if (s.holding) s.release();
                },
                onTap: () => s.sheetOpen ? s.openSheet(false) : s.jump(),
                child: CustomPaint(
                  painter: HomePainter(s, widget.art),
                  size: Size.infinite,
                ),
              ),
              ListenableBuilder(
                listenable: s,
                builder: (context, _) {
                  final show = Curves.easeOutCubic.transform(
                    ramp(s.time, .9, 1.5),
                  );
                  if (show == 0) return const SizedBox();
                  return Stack(
                    children: [
                      for (final (i, h) in s.pages.indexed)
                        if ((i - s.pos).abs() < .6)
                          Positioned(
                            key: ValueKey(h),
                            top: titleTop,
                            left: 24 + (i - s.pos) * box.maxWidth * .55,
                            width: box.maxWidth - 48,
                            child: Opacity(
                              opacity:
                                  show *
                                  (1 - (i - s.pos).abs() * 2).clamp(0, 1),
                              child: _Title(
                                h,
                                '${h.when}, ${_date(h)}',
                                k: k,
                                on: s.picked.contains(h),
                                onToggle: s.booked.containsKey(h)
                                    ? null
                                    : () {
                                        s.toggle(h);
                                        _save();
                                      },
                              ),
                            ),
                          ),
                      // Keys keep a press alive while the titles change.
                      Positioned(
                        key: const ValueKey('header'),
                        top: pad.top + 8,
                        left: 24,
                        right: 24,
                        child: Opacity(
                          opacity: show,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(
                                days: _days,
                                done: s.booked.length,
                                all: s.picked.length,
                                onRestart: widget.onRestart,
                              ),
                              SizedBox(height: 14 * k),
                              _Tabs(s, widget.art),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        key: const ValueKey('sheet'),
                        left: 0,
                        right: 0,
                        bottom: -shut * (1 - show),
                        height: shut + (open - shut) * max(0, s.sheet),
                        child: PeopleSheet(
                          s,
                          date: _date(s.now),
                          low: low,
                          onBook: (i) {
                            s.book(s.now, i);
                            _save();
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.days,
    required this.done,
    required this.all,
    required this.onRestart,
  });
  final int days, done, all;
  final VoidCallback onRestart;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Row(
      children: [
        Expanded(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$days days to go', style: T.heading),
                Text(
                  all == 0
                      ? 'Nothing on your list yet'
                      : done == all
                      ? 'Everything is booked'
                      : '$done of $all booked',
                  style: T.small,
                ),
              ],
            ),
          ),
        ),
        Press(
          label: 'Start over',
          onTap: onRestart,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.replay_rounded, size: 21, color: C.ink),
            ),
          ),
        ),
      ],
    ),
  );
}

/// The six objects, small. Tap one to go straight to it.
class _Tabs extends StatelessWidget {
  const _Tabs(this.s, this.art);
  final Pager s;
  final Sprites art;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 50,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final (i, h) in s.pages.indexed)
          Flexible(
            child: Press(
              label: s.booked.containsKey(h) ? '${h.label}, booked' : h.label,
              onTap: () => s.show(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 240),
                curve: Curves.easeOutCubic,
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: i == s.target
                      ? Colors.white
                      : Colors.white.withValues(alpha: .42),
                  border: Border.all(
                    color: i == s.target ? C.accent : const Color(0x00D6185F),
                    width: 2,
                  ),
                ),
                child: CustomPaint(
                  painter: _Mini(art[h.sprite], s.booked.containsKey(h)),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class _Mini extends CustomPainter {
  _Mini(this.art, this.done);
  final Turntable art;
  final bool done;
  @override
  void paint(Canvas c, Size z) {
    final full = z.shortestSide * .68 / art.info.reach;
    drawObject(
      c,
      art,
      0,
      z.center(Offset(0, -full * (art.info.foot - art.info.reach / 2) * .7)),
      full,
    );
    if (done) drawTick(c, Offset(z.width - 5, 6), 8);
  }

  @override
  bool shouldRepaint(_Mini o) => o.done != done || o.art != art;
}

class _Title extends StatelessWidget {
  const _Title(
    this.h,
    this.when, {
    required this.k,
    required this.on,
    required this.onToggle,
  });
  final Help h;
  final String when;
  final double k;
  final bool on;

  /// Null once it is booked.
  final VoidCallback? onToggle;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: IgnorePointer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 56 * k,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    h.label,
                    style: T.title.copyWith(fontSize: 48 * k),
                  ),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(when, style: T.body, maxLines: 1),
              ),
            ],
          ),
        ),
      ),
      if (onToggle != null)
        Press(
          label: on ? 'Remove from my list' : 'Add to my list',
          onTap: onToggle,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: on ? C.accent : Colors.white,
            ),
            child: Icon(
              on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 23,
              color: on ? Colors.white : C.ink,
            ),
          ),
        ),
    ],
  );
}
