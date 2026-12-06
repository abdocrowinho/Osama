import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/contact/presentation/state/contact_state.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_card.dart';

class ContactChannels extends StatelessWidget {
  const ContactChannels({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<ContactCubit, ContactState>(
        builder: (context, state) {
          final info = state.info;
          void open(ContactChannel channel) =>
              context.read<ContactCubit>().onIntent(ChannelPressed(channel));

          final cards = <Widget>[
            ContactCard(
              channel: ContactChannel.whatsapp,
              label: 'واتساب',
              value: info.whatsapp,
              placeholder: Placeholders.whatsapp,
              primary: true,
              onTap: () => open(ContactChannel.whatsapp),
            ),
            ContactCard(
              channel: ContactChannel.call,
              label: 'اتصال',
              value: info.phone,
              placeholder: Placeholders.phone,
              onTap: () => open(ContactChannel.call),
            ),
            ContactCard(
              channel: ContactChannel.map,
              label: 'العنوان',
              value: info.address,
              placeholder: Placeholders.address,
              showMap: true,
              onTap: () => open(ContactChannel.map),
            ),
            ContactCard(
              channel: ContactChannel.email,
              label: 'البريد',
              value: info.email,
              placeholder: Placeholders.email,
              onTap: () => open(ContactChannel.email),
            ),
          ];

          if (Layout.isMobile(context)) {
            return Column(
              children: [
                _pair(cards[0], cards[1], 0),
                const SizedBox(height: 12),
                _pair(cards[2], cards[3], 2),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(child: _card(cards[i], i)),
              ],
            ],
          );
        },
      );

  Widget _pair(Widget a, Widget b, int index) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _card(a, index)),
          const SizedBox(width: 12),
          Expanded(child: _card(b, index + 1)),
        ],
      );

  Widget _card(Widget card, int index) => Reveal(
        delay: Duration(milliseconds: 65 * index),
        rise: 0.025,
        scaleFrom: 0.995,
        duration: const Duration(milliseconds: 500),
        child: card,
      );
}

class ContactTail extends StatelessWidget {
  const ContactTail({super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: const EdgeInsets.only(top: 34),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              context.palette.hairline,
              context.palette.hairline.withValues(alpha: 0),
            ],
          ),
        ),
      );
}
