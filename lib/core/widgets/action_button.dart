// Rectangular button with a hairline border. No rounded "app" look.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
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

  Color get _accent =>
      _onDarkBackground ? AppColors.ivory : AppColors.charcoal;

  Color get _background {
    if (_solid) return _hovered ? _accent.withValues(alpha: 0.88) : _accent;
    return _hovered ? _accent.withValues(alpha: 0.1) : Colors.transparent;
  }

  Color get _foreground => _solid
      ? (_onDarkBackground ? AppColors.charcoal : AppColors.ivory)
      : _accent;

  @override
  Widget build(BuildContext context) {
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
          child: AnimatedScale(
            scale: _hovered ? 1.015 : 1,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 16),
              decoration: BoxDecoration(
                color: _background,
                border: Border.all(color: _accent, width: 1),
              ),
              child: Text(widget.label,
                  style: AppText.body(15,
                      color: _foreground, weight: FontWeight.w500)),
            ),
          ),
        ),
      ),
    );
  }
}
