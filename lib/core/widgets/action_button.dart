// Rectangular button with a hairline border. No rounded "app" look.
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';

enum ActionButtonStyle { solidLight, outlineLight, solidDark, outlineDark }

class ActionButton extends StatefulWidget {
  const ActionButton({
    super.key,
    required this.label,
    required this.onTap,
    this.style = ActionButtonStyle.solidDark,
  });

  final String label;
  final VoidCallback onTap;
  final ActionButtonStyle style;

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _hovered = false;

  bool get _onDarkBackground =>
      widget.style == ActionButtonStyle.solidLight ||
      widget.style == ActionButtonStyle.outlineLight;

  bool get _solid =>
      widget.style == ActionButtonStyle.solidLight ||
      widget.style == ActionButtonStyle.solidDark;

  Color _accent(AppPalette palette) =>
      _onDarkBackground ? palette.onPanel : palette.textPrimary;

  Color _background(AppPalette palette) {
    final accent = _accent(palette);
    if (_solid) return _hovered ? accent.withValues(alpha: 0.88) : accent;
    return _hovered ? accent.withValues(alpha: 0.1) : Colors.transparent;
  }

  Color _foreground(AppPalette palette) {
    if (!_solid) return _accent(palette);
    return _onDarkBackground ? palette.panel : palette.background;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accent = _accent(palette);
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        behavior: HitTestBehavior.opaque,
        child: AnimatedSlide(
          offset: _hovered ? const Offset(0, -0.06) : Offset.zero,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
            decoration: BoxDecoration(
              color: _solid ? _background(palette) : palette.glassFill,
              border: Border.all(
                color: _solid
                    ? accent
                    : accent.withValues(alpha: _hovered ? 0.9 : 0.55),
                width: 1,
              ),
              gradient: _solid
                  ? null
                  : LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        palette.glassHighlight.withValues(alpha: 0.22),
                        palette.glassFill.withValues(alpha: 0.06),
                      ],
                    ),
            ),
            child: Text(
              widget.label,
              style: AppText.body(15,
                  color: _foreground(palette), weight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
