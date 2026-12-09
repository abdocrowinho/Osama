import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';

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
          transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
          constraints: BoxConstraints.tightFor(
            height: mobile ? 82 : 92,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: mobile ? 14 : 16,
            vertical: mobile ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: _hovered
                ? Color.alphaBlend(accent.withValues(alpha: .07), palette.panel)
                : palette.panel,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: accent.withValues(alpha: _hovered ? .85 : .22),
            ),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: _hovered ? .18 : .045),
                blurRadius: _hovered ? 18 : 7,
                offset: Offset(0, _hovered ? 7 : 3),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.label(color: accent).copyWith(
                  fontSize: mobile ? 11 : 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                value,
                maxLines: widget.showMap ? 2 : 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  mobile ? 10 : 11,
                  color: hasValue
                      ? palette.onPanel
                      : palette.onPanel.withValues(alpha: .48),
                  weight: FontWeight.w500,
                ).copyWith(height: 1.25),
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
