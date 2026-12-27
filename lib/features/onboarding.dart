import 'package:flutter/material.dart' hide Step;
import 'package:flutter/scheduler.dart';
import '../core/buttons.dart';
import '../core/help.dart';
import '../core/headline.dart';
import '../core/sprites.dart';
import '../core/theme.dart';
import 'scene.dart';
import 'scene_painter.dart';

/// Spin the ring, throw things about, shut the box.
class Onboarding extends StatefulWidget {
  const Onboarding({super.key, required this.art, required this.onDone});
  final Sprites art;
  final void Function(Set<Help> picks) onDone;
  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding>
    with SingleTickerProviderStateMixin {
  final s = Scene();
  late final Ticker _ticker;
  Duration _last = Duration.zero, _moved = Duration.zero;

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

  double _gap(Duration? now) {
    final n = now ?? Duration.zero;
    final d = (n - _moved).inMicroseconds / 1e6;
    _moved = n;
    return d.clamp(.004, .1).toDouble();
  }

  void _down(DragDownDetails d) {
    _moved = Duration.zero;
    if (s.step == Step.ring) s.holding = true;
    if (s.step == Step.pick) s.grab(d.localPosition);
  }

  void _move(DragUpdateDetails d) {
    final dt = _gap(d.sourceTimeStamp);
    switch (s.step) {
      case Step.ring:
        s.spinBy(d.delta.dx, dt);
      case Step.pick:
        s.drag(d.localPosition, d.delta, dt);
      case Step.wrap:
        s.pullLid(d.delta.dy);
    }
  }

  void _up() {
    s.holding = false;
    s.pullingLid = false;
    s.drop();
  }

  void _next() => switch (s.step) {
    Step.ring => s.go(Step.pick),
    Step.pick => s.picked == 0 ? null : s.go(Step.wrap),
    Step.wrap =>
      s.shut
          ? widget.onDone({
              for (final b in s.bodies)
                if (b.picked && b.help != null) b.help!,
            })
          : s.close(),
  };

  (String, String, String) get _words => switch (s.step) {
    Step.ring => (
      'They said yes.',
      'Now the fun part.',
      'Give the ring a spin',
    ),
    Step.pick => (
      'What do you',
      'need help with?',
      'Tap to pick. Throw them about.',
    ),
    Step.wrap when s.shut => (
      'All wrapped up.',
      'Go celebrate.',
      'We’ll find the right people for you',
    ),
    Step.wrap => ('Now pull', 'the lid down', 'And leave the rest to us'),
  };

  String get _button => switch (s.step) {
    Step.ring => 'Let’s plan it',
    Step.pick when s.picked == 0 => 'Pick at least one',
    Step.pick => 'Wrap ${s.picked == 1 ? 'it' : 'all ${s.picked}'} up',
    Step.wrap when s.shut => 'Open my wedding',
    Step.wrap => 'Close it for me',
  };

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          s.layout(box.biggest, pad);
          return Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onPanDown: _down,
                onPanUpdate: _move,
                onPanEnd: (_) => _up(),
                onPanCancel: _up,
                onTapUp: (d) {
                  final b = s.step == Step.pick
                      ? s.bodyAt(d.localPosition)
                      : null;
                  if (b != null) s.toggle(b);
                  if (s.step == Step.ring) s.speed = 3.2;
                },
                child: CustomPaint(
                  painter: ScenePainter(s, widget.art),
                  size: Size.infinite,
                ),
              ),
              Positioned(
                top: pad.top + 8,
                left: 24,
                right: 24,
                child: ListenableBuilder(
                  listenable: s,
                  builder: (_, __) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _Top(
                        step: s.step.index,
                        onBack: s.step == Step.ring
                            ? null
                            : () => s.go(
                                s.step == Step.pick ? Step.ring : Step.pick,
                              ),
                      ),
                      SizedBox(height: 14 * s.k),
                      IgnorePointer(child: Headline(_words, s.k)),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: pad.bottom > 16 ? pad.bottom : 16,
                child: ListenableBuilder(
                  listenable: s,
                  builder: (_, __) => GoButton(
                    _button,
                    on: s.step != Step.pick || s.picked > 0,
                    quiet: s.step == Step.wrap && !s.shut,
                    onTap: _next,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Top extends StatelessWidget {
  const _Top({required this.step, required this.onBack});
  final int step;
  final VoidCallback? onBack;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 44,
    child: Row(
      children: [
        AnimatedSize(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: onBack == null
              ? const SizedBox(height: 44)
              : Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Press(
                    label: 'Back',
                    onTap: onBack,
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 21,
                          color: C.ink,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
        for (var i = 0; i < 3; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 360),
            curve: Curves.easeOutCubic,
            width: i == step ? 30 : 8,
            height: 8,
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: i <= step ? C.accent : const Color(0xFFD5D3DA),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    ),
  );
}
