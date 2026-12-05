// What the visitor typed in the optional contact form.
import 'package:equatable/equatable.dart';

class ContactForm extends Equatable {
  const ContactForm({
    this.name = '',
    this.phone = '',
    this.service = '',
    this.message = '',
  });

  final String name;
  final String phone;
  final String service;
  final String message;

  ContactForm copyWith({
    String? name,
    String? phone,
    String? service,
    String? message,
  }) =>
      ContactForm(
        name: name ?? this.name,
        phone: phone ?? this.phone,
        service: service ?? this.service,
        message: message ?? this.message,
      );

  @override
  List<Object?> get props => [name, phone, service, message];
}
