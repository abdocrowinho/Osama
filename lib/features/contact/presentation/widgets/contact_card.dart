// One glass card per contact channel: ring icon, micro-label, value.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_channel_icon.dart';
import 'package:osama_marble/features/contact/presentation/widgets/map_tile.dart';

class ContactCard extends StatefulWidget {
  const ContactCard({
    super.key,
    required this.channel,
    required this.label,
    required this.value,
    required this.placeholder,
    this.primary = false,
    this.showMap = false,
    this.onTap,
  });

  final ContactChannel channel;
  final String label;
  final String? value;
  final String placeholder;
  final bool primary;
  final bool showMap;
  final VoidCallback? onTap;

  @override
  State<ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<ContactCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mobile = Layout.isMobile(context);
    final hasValue = (widget.value ?? '').isNotEmpty;
    final value = hasValue ? _isolate(widget.value!) : widget.placeholder;
    final lift = _hovered ? -6.0 : 0.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          transform: Matrix4.translationValues(0, lift, 0),
          padding: EdgeInsets.all(mobile ? 16 : 22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.glassHighlight.withValues(
                  alpha: palette.isDark
                      ? (widget.primary ? 0.16 : 0.07)
                      : (widget.primary ? 0.34 : 0.18),
                ),
                palette.glassFill.withValues(
                  alpha: palette.isDark
                      ? (widget.primary ? 0.30 : 0.16)
                      : (widget.primary ? 0.92 : 0.72),
                ),
              ],
            ),
            border: Border.all(
              color: _hovered || widget.primary
                  ? palette.brass.withValues(alpha: 0.55)
                  : palette.glassBorder,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: _hovered ? 0.10 : 0.05),
                blurRadius: _hovered ? 26 : 14,
                offset: Offset(0, _hovered ? 12 : 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _Ring(channel: widget.channel, turned: _hovered, primary: widget.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: AppText.label(color: palette.muted).copyWith(
                        fontSize: mobile ? 10 : 11,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: mobile ? 14 : 18),
              Text(
                value,
                maxLines: widget.showMap ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  mobile ? 13 : 15,
                  color: hasValue ? palette.textPrimary : palette.muted,
                  weight: FontWeight.w500,
                ).copyWith(height: 1.45),
              ),
              if (widget.showMap) ...[
                SizedBox(height: mobile ? 10 : 12),
                MapTile(height: mobile ? 42 : 54),
              ],
              if (widget.primary) ...[
                SizedBox(height: mobile ? 12 : 16),
                _WhatsAppPill(hovered: _hovered, label: widget.label),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The value stays in reading order inside the Arabic sentence.
String _isolate(String value) =>
    value.startsWith('+') || value.contains('@') ? '\u202A$value\u202C' : value;

class _Ring extends StatelessWidget {
  const _Ring({required this.channel, required this.turned, required this.primary});

  final ContactChannel channel;
  final bool turned;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedRotation(
      turns: turned ? 0.03 : 0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 420),
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.brass.withValues(alpha: turned || primary ? 0.16 : 0.07),
          border: Border.all(
            color: palette.brass.withValues(alpha: turned || primary ? 0.7 : 0.35),
          ),
        ),
        child: Center(child: ChannelIcon(channel: channel, size: 18)),
      ),
    );
  }
}

class _WhatsAppPill extends StatelessWidget {
  const _WhatsAppPill({required this.hovered, required this.label});

  final bool hovered;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(
        color: palette.brass.withValues(alpha: hovered ? 1 : 0.9),
        borderRadius: BorderRadius.circular(999),
        boxShadow: [
          BoxShadow(
            color: palette.brass.withValues(alpha: hovered ? 0.35 : 0.16),
            blurRadius: hovered ? 18 : 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_outward, size: 13, color: palette.panel),
          const SizedBox(width: 6),
          Text(
            'افتح $label',
            style: AppText.body(12, color: palette.panel, weight: FontWeight.w500)
                .copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}
