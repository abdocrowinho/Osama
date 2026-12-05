// Validation rules of the contact form.
import 'package:osama_marble/features/contact/domain/entities/contact_form.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_form_errors.dart';

class ValidateContactForm {
  const ValidateContactForm();

  static final _phonePattern = RegExp(r'^\+?[0-9\u0660-\u0669 ]{8,16}$');

  ContactFormErrors call(ContactForm form) => ContactFormErrors(
        name: form.name.trim().length < 2 ? 'اكتب اسمك' : null,
        phone: _phonePattern.hasMatch(form.phone.trim())
            ? null
            : 'اكتب رقم هاتف صحيح',
      );
}
