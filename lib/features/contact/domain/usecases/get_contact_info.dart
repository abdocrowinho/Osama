// Returns the contact details.
import 'package:osama_marble/features/contact/domain/entities/contact_info.dart';
import 'package:osama_marble/features/contact/domain/repositories/contact_repository.dart';

class GetContactInfo {
  const GetContactInfo(this._repository);

  final ContactRepository _repository;

  ContactInfo call() => _repository.load();
}
