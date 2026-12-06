// Architectural rectangular button with a precise brass detail.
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
    if (_solid) return _hovered ? palette.brass : accent;
    return _hovered ? accent.withValues(alpha: 0.09) : Colors.transparent;
  }

  Color _foreground(AppPalette palette) {
    if (!_solid) return _hovered ? palette.brass : _accent(palette);
    if (_hovered) return palette.panel;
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
          offset: _hovered ? const Offset(0, -0.045) : Offset.zero,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 280),
            padding: const EdgeInsetsDirectional.fromSTEB(25, 15, 19, 15),
            decoration: BoxDecoration(
              color: _solid ? _background(palette) : palette.glassFill,
              border: Border.all(
                color: _solid
                    ? (_hovered ? palette.brass : accent)
                    : accent.withValues(alpha: _hovered ? 0.9 : 0.58),
                width: 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.label,
                  style: AppText.body(
                    14,
                    color: _foreground(palette),
                    weight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 18),
                Icon(
                  Icons.arrow_outward_rounded,
                  size: 16,
                  color: _solid && !_hovered
                      ? _foreground(palette)
                      : palette.brass,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
