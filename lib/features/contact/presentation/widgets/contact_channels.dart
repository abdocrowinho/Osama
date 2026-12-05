// WhatsApp, phone and map lines. Missing values show a clear placeholder.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/contact/presentation/state/contact_state.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_channel_icon.dart';

class ContactChannels extends StatelessWidget {
  const ContactChannels({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ContactCubit, ContactState>(
    builder: (context, state) {
      final info = state.info;
      return Column(
        children: [
          _ChannelLine(
            channel: ContactChannel.whatsapp,
            title: 'واتساب',
            value: info.whatsapp,
            placeholder: Placeholders.whatsapp,
          ),
          _ChannelLine(
            channel: ContactChannel.call,
            title: 'اتصال',
            value: info.phone,
            placeholder: Placeholders.phone,
          ),
          _ChannelLine(
            channel: ContactChannel.map,
            title: 'العنوان',
            value: info.address,
            placeholder: Placeholders.address,
          ),
          _ChannelLine(
            channel: ContactChannel.email,
            title: 'البريد الإلكتروني',
            value: info.email,
            placeholder: Placeholders.email,
          ),
        ],
      );
    },
  );
}

class _ChannelLine extends StatefulWidget {
  const _ChannelLine({
    required this.channel,
    required this.title,
    required this.value,
    required this.placeholder,
  });

  final ContactChannel channel;
  final String title;
  final String? value;
  final String placeholder;

  @override
  State<_ChannelLine> createState() => _ChannelLineState();
}

class _ChannelLineState extends State<_ChannelLine> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final hasValue = (widget.value ?? '').isNotEmpty;
    return Reveal(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<ContactCubit>().onIntent(
            ChannelPressed(widget.channel),
          ),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 26),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: context.palette.hairline)),
            ),
            child: Row(
              children: [
                Expanded(child: _lines(hasValue)),
                AnimatedSlide(
                  offset: _hovered ? const Offset(-0.18, 0) : Offset.zero,
                  duration: const Duration(milliseconds: 300),
                  child: ChannelIcon(channel: widget.channel),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _lines(bool hasValue) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(widget.title, style: AppText.display(32)),
      const SizedBox(height: 4),
      Text(
        hasValue ? _isolate(widget.value!) : widget.placeholder,
        style: AppText.body(15, color: context.palette.muted),
      ),
    ],
  );
}

/// Keeps phone numbers in left-to-right order inside the Arabic line.
String _isolate(String value) =>
    value.startsWith('+') || value.contains('@') ? '\u202A$value\u202C' : value;
