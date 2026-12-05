// Short optional form: name, phone, service, message. Sends via WhatsApp.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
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
    return Reveal(
      delay: const Duration(milliseconds: 150),
      child: BlocBuilder<ContactCubit, ContactState>(
        builder: (context, state) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            const SizedBox(height: 28),
            ActionButton(
              label: 'أرسل عبر واتساب',
              onTap: () => cubit.onIntent(const FormSubmitted()),
            ),
          ],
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
        padding: const EdgeInsets.only(bottom: 22),
        child: TextField(
          onChanged: onChanged,
          maxLines: maxLines,
          keyboardType: keyboardType,
          cursorColor: AppColors.charcoal,
          style: AppText.body(17),
          decoration: _decoration(label, error),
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
        padding: const EdgeInsets.only(bottom: 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('نوع الخدمة',
                style: AppText.body(15, color: AppColors.stone)),
            const SizedBox(height: 12),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final option in options)
                _ServiceChip(
                  label: option,
                  selected: option == value,
                  onTap: () => onChanged(option == value ? '' : option),
                ),
            ]),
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
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            decoration: BoxDecoration(
              color: selected ? AppColors.charcoal : Colors.transparent,
              border: Border.all(
                color: selected ? AppColors.charcoal : AppColors.hairline,
              ),
            ),
            child: Text(label,
                style: AppText.body(14,
                    color: selected ? AppColors.ivory : AppColors.ink)),
          ),
        ),
      );
}

InputDecoration _decoration(String label, String? error) => InputDecoration(
      labelText: label,
      errorText: error,
      labelStyle: AppText.body(15, color: AppColors.stone),
      errorStyle: AppText.body(13, color: const Color(0xFF8C3B2E)),
      enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.hairline)),
      focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.charcoal)),
      errorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF8C3B2E))),
      focusedErrorBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF8C3B2E))),
    );
