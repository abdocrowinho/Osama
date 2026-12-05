// Source of the contact details.
import 'package:osama_marble/features/contact/domain/entities/contact_info.dart';

abstract interface class ContactRepository {
  ContactInfo load();
}
