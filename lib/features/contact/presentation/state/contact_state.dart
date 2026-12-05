// Contact section state.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_form.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_form_errors.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_info.dart';

class ContactState extends Equatable {
  const ContactState({
    this.info = const ContactInfo(),
    this.form = const ContactForm(),
    this.errors = const ContactFormErrors(),
    this.showErrors = false,
  });

  final ContactInfo info;
  final ContactForm form;
  final ContactFormErrors errors;
  final bool showErrors;

  ContactState copyWith({
    ContactForm? form,
    ContactFormErrors? errors,
    bool? showErrors,
  }) =>
      ContactState(
        info: info,
        form: form ?? this.form,
        errors: errors ?? this.errors,
        showErrors: showErrors ?? this.showErrors,
      );

  @override
  List<Object?> get props => [info, form, errors, showErrors];
}
