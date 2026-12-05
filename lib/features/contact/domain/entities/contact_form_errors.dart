// Validation result. Null means the field is fine.
import 'package:equatable/equatable.dart';

class ContactFormErrors extends Equatable {
  const ContactFormErrors({this.name, this.phone});

  final String? name;
  final String? phone;

  bool get hasErrors => name != null || phone != null;

  @override
  List<Object?> get props => [name, phone];
}
