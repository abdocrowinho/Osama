// Builds the links behind the contact buttons. Returns null while the real
// number has not been supplied, so no fake link is ever opened.
import 'package:osama_marble/features/contact/domain/entities/contact_form.dart';
import 'package:osama_marble/features/contact/domain/entities/contact_info.dart';

class BuildContactUri {
  const BuildContactUri();

  Uri? whatsapp(ContactInfo info, {ContactForm? form}) {
    final digits = _digitsOnly(info.whatsapp);
    if (digits.isEmpty) return null;
    return Uri.https('wa.me', '/$digits', {'text': _message(form)});
  }

  Uri? call(ContactInfo info) {
    final number = (info.phone ?? '').replaceAll(' ', '');
    return number.isEmpty ? null : Uri(scheme: 'tel', path: number);
  }

  Uri? email(ContactInfo info, {ContactForm? form}) {
    final address = (info.email ?? '').trim();
    if (address.isEmpty) return null;
    final subject = Uri.encodeComponent('استفسار عن أعمال الرخام');
    final body = Uri.encodeComponent(_message(form));
    return Uri.parse('mailto:$address?subject=$subject&body=$body');
  }

  /// The saved map link wins; otherwise the address itself opens Google Maps.
  Uri? map(ContactInfo info) {
    final url = info.mapUrl?.trim() ?? '';
    if (url.isNotEmpty) return Uri.tryParse(url);
    final address = (info.address ?? '').trim();
    if (address.isEmpty) return null;
    return Uri.https('www.google.com', '/maps/search/', {
      'api': '1',
      'query': address,
    });
  }

  String _digitsOnly(String? value) =>
      (value ?? '').replaceAll(RegExp(r'[^0-9]'), '');

  String _message(ContactForm? form) {
    if (form == null || form.name.trim().isEmpty) {
      return 'السلام عليكم، أريد معاينة وعرض سعر.';
    }
    final parts = <String>[
      'السلام عليكم، أنا ${form.name.trim()}.',
      if (form.service.isNotEmpty) 'الخدمة المطلوبة: ${form.service}.',
      if (form.message.trim().isNotEmpty) form.message.trim(),
      'رقمي: ${form.phone.trim()}',
    ];
    return parts.join('\n');
  }
}
