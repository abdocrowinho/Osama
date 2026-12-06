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

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints.tightFor(
            height: mobile ? 178 : 204,
          ),
          padding: EdgeInsets.all(mobile ? 14 : 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                palette.glassHighlight.withValues(
                  alpha: palette.isDark
                      ? (widget.primary ? 0.14 : 0.07)
                      : (widget.primary ? 0.30 : 0.16),
                ),
                palette.glassFill.withValues(
                  alpha: palette.isDark
                      ? (widget.primary ? 0.26 : 0.15)
                      : (widget.primary ? 0.90 : 0.72),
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
                color: Colors.black.withValues(alpha: _hovered ? 0.09 : 0.04),
                blurRadius: _hovered ? 20 : 12,
                offset: Offset(0, _hovered ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Ring(
                    channel: widget.channel,
                    turned: _hovered,
                    primary: widget.primary,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label(color: palette.muted).copyWith(
                        fontSize: mobile ? 10 : 11,
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                value,
                maxLines: widget.showMap ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  mobile ? 12 : 14,
                  color: hasValue ? palette.textPrimary : palette.muted,
                  weight: FontWeight.w500,
                ).copyWith(height: 1.4),
              ),
              if (widget.showMap) ...[
                SizedBox(height: mobile ? 8 : 10),
                MapTile(height: mobile ? 34 : 42),
              ],
              if (widget.primary) ...[
                SizedBox(height: mobile ? 8 : 10),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _WhatsAppPill(
                    hovered: _hovered,
                    label: widget.label,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

String _isolate(String value) =>
    value.startsWith('+') || value.contains('@') ? '\u202A$value\u202C' : value;

class _Ring extends StatelessWidget {
  const _Ring({
    required this.channel,
    required this.turned,
    required this.primary,
  });

  final ContactChannel channel;
  final bool turned;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return AnimatedRotation(
      turns: turned ? 0.03 : 0,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.brass.withValues(
            alpha: turned || primary ? 0.15 : 0.07,
          ),
          border: Border.all(
            color: palette.brass.withValues(
              alpha: turned || primary ? 0.65 : 0.32,
            ),
          ),
        ),
        child: Center(child: ChannelIcon(channel: channel, size: 17)),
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
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: palette.brass.withValues(alpha: hovered ? 1 : 0.88),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_outward, size: 12, color: palette.panel),
          const SizedBox(width: 5),
          Text(
            'افتح $label',
            style: AppText.body(
              11,
              color: palette.panel,
              weight: FontWeight.w500,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}
