// Compact contact form card. Keeps the existing WhatsApp submission flow.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/contact/presentation/state/contact_state.dart';

class ContactFormView extends StatelessWidget {
  const ContactFormView({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ContactCubit>();
    final palette = context.palette;
    final mobile = Layout.isMobile(context);
    return Reveal(
      delay: const Duration(milliseconds: 120),
      child: Container(
        padding: EdgeInsets.all(mobile ? 18 : 24),
        decoration: BoxDecoration(
          color: palette.panel,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: palette.hairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.045),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: BlocBuilder<ContactCubit, ContactState>(
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 34,
                height: 3,
                decoration: BoxDecoration(
                  color: palette.brass,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              Text('خلّينا نتكلم', style: AppText.display(mobile ? 23 : 27)),
              const SizedBox(height: 5),
              Text(
                'احكيلنا عن طلبك وهنرجع نتواصل معاك.',
                style: AppText.body(13, color: palette.muted),
              ),
              const SizedBox(height: 22),
              _Field(
                label: 'الاسم',
                error: state.showErrors ? state.errors.name : null,
                onChanged: (v) => cubit.onIntent(NameChanged(v)),
              ),
              _Field(
                label: 'رقم الهاتف',
                error: state.showErrors ? state.errors.phone : null,
                keyboardType: TextInputType.phone,
                onChanged: (v) => cubit.onIntent(PhoneChanged(v)),
              ),
              _ServicePicker(
                options: state.info.serviceOptions,
                value: state.form.service,
                onChanged: (v) => cubit.onIntent(ServiceChanged(v)),
              ),
              _Field(
                label: 'رسالتك',
                maxLines: 3,
                onChanged: (v) => cubit.onIntent(MessageChanged(v)),
              ),
              const SizedBox(height: 4),
              SizedBox(
                width: double.infinity,
                child: ActionButton(
                  label: 'أرسل عبر واتساب',
                  onTap: () => cubit.onIntent(const FormSubmitted()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.onChanged,
    this.error,
    this.maxLines = 1,
    this.keyboardType,
  });

  final String label;
  final String? error;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      onChanged: onChanged,
      maxLines: maxLines,
      keyboardType: keyboardType,
      cursorColor: context.palette.textPrimary,
      style: AppText.body(14, color: context.palette.textPrimary),
      decoration: InputDecoration(
        hintText: label,
        errorText: error,
        hintStyle: AppText.body(13, color: context.palette.muted),
        filled: true,
        fillColor: context.palette.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: context.palette.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: context.palette.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: BorderSide(color: context.palette.brass, width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: Color(0xFFB0321F)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(9),
          borderSide: const BorderSide(color: Color(0xFF8C3B2E)),
        ),
      ),
    ),
  );
}

class _ServicePicker extends StatelessWidget {
  const _ServicePicker({
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('نوع الخدمة', style: AppText.body(13, color: context.palette.muted)),
        const SizedBox(height: 9),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            for (final option in options)
              _ServiceChip(
                label: option,
                selected: option == value,
                onTap: () => onChanged(option == value ? '' : option),
              ),
          ],
        ),
      ],
    ),
  );
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MouseRegion(
    cursor: SystemMouseCursors.click,
    child: GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: selected
              ? (context.palette.isDark
                  ? context.palette.brass
                  : context.palette.textPrimary)
              : context.palette.surface,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? context.palette.textPrimary : context.palette.hairline,
          ),
        ),
        child: Text(
          label,
          style: AppText.body(
            11,
            color: selected
                ? (context.palette.isDark
                    ? context.palette.panel
                    : context.palette.onPanel)
                : context.palette.textPrimary,
          ),
        ),
      ),
    ),
  );
}
