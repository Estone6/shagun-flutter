import 'package:flutter/material.dart';
import 'theme.dart';

/// Shrinks a little under the finger.
class Press extends StatefulWidget {
  const Press({
    super.key,
    required this.child,
    required this.onTap,
    this.label,
  });
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  @override
  State<Press> createState() => _PressState();
}

class _PressState extends State<Press> {
  bool _down = false;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    excludeSemantics: widget.label != null,
    onTap: widget.label != null ? widget.onTap : null,
    enabled: widget.onTap != null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapUp: (_) => setState(() => _down = false),
      onTapCancel: () => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? .96 : 1,
        duration: Duration(milliseconds: _down ? 90 : 220),
        curve: Curves.easeOutCubic,
        child: widget.child,
      ),
    ),
  );
}

class BigButton extends StatelessWidget {
  const BigButton(this.text, {super.key, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    child: Container(
      constraints: const BoxConstraints(
        minHeight: 58,
        minWidth: double.infinity,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: C.accent,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: T.heading.copyWith(fontSize: 18, color: Colors.white),
      ),
    ),
  );
}

class PlainButton extends StatelessWidget {
  const PlainButton(this.text, {super.key, required this.onTap});
  final String text;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Press(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
      child: Text(text, style: T.strong.copyWith(color: C.accent)),
    ),
  );
}

/// The one big button at the foot of a screen.
class GoButton extends StatelessWidget {
  const GoButton(
    this.text, {
    required this.on,
    required this.quiet,
    required this.onTap,
    this.quietColor = Colors.white,
  });
  final String text;
  final bool on, quiet;
  final VoidCallback onTap;
  final Color quietColor;
  @override
  Widget build(BuildContext context) => Press(
    onTap: on ? onTap : null,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: !on
            ? const Color(0xFFDDDBE1)
            : quiet
            ? quietColor
            : C.accent,
        borderRadius: BorderRadius.circular(29),
        boxShadow: on && !quiet
            ? const [
                BoxShadow(
                  color: Color(0x47D6185F),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ]
            : null,
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: Text(
          text,
          key: ValueKey(text),
          style: T.heading.copyWith(
            color: !on
                ? const Color(0xFF66616B)
                : quiet
                ? C.accent
                : Colors.white,
          ),
        ),
      ),
    ),
  );
}
