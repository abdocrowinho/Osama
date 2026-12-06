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

  Color _accent() => switch (widget.channel) {
        ContactChannel.whatsapp => const Color(0xFF238B57),
        ContactChannel.call => const Color(0xFF477DA8),
        ContactChannel.map => const Color(0xFFB47745),
        ContactChannel.email => const Color(0xFF7770A8),
      };

  String _marbleAsset() => switch (widget.channel) {
        ContactChannel.whatsapp => 'assets/images/indian_green.png',
        ContactChannel.call => 'assets/images/calacatta.png',
        ContactChannel.map => 'assets/images/glala.png',
        ContactChannel.email => 'assets/images/galaxy.png',
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final mobile = Layout.isMobile(context);
    final accent = _accent();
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
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          constraints: BoxConstraints.tightFor(
            height: mobile ? 82 : 92,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? 9 : 12,
            vertical: mobile ? 8 : 10,
          ),
          decoration: BoxDecoration(
            color: palette.panel,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: accent.withValues(alpha: _hovered ? .65 : .22),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: _hovered ? .12 : .045),
                blurRadius: _hovered ? 13 : 7,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.asset(
                  _marbleAsset(),
                  width: mobile ? 27 : 32,
                  height: mobile ? 27 : 32,
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: mobile ? 7 : 9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ChannelIcon(
                          channel: widget.channel,
                          size: mobile ? 14 : 16,
                          color: accent,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            widget.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label(color: accent).copyWith(
                              fontSize: mobile ? 10 : 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      value,
                      maxLines: widget.showMap ? 2 : 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.body(
                        mobile ? 9 : 10,
                        color: hasValue ? palette.textPrimary : palette.muted,
                        weight: FontWeight.w500,
                      ).copyWith(height: 1.25),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_outward_rounded,
                size: 13,
                color: accent.withValues(alpha: .8),
              ),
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
        width: 29,
        height: 29,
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
        child: Center(child: ChannelIcon(channel: channel, size: 14)),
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
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: palette.brass.withValues(alpha: hovered ? 1 : 0.88),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.arrow_outward, size: 10, color: palette.panel),
          const SizedBox(width: 4),
          Text(
            'افتح $label',
            style: AppText.body(
              10,
              color: palette.panel,
              weight: FontWeight.w500,
            ).copyWith(height: 1.2),
          ),
        ],
      ),
    );
  }
}
