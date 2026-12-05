// Contact details. Map link is intentionally
// empty: fill them in here once they are known.
import 'package:osama_marble/features/contact/domain/entities/contact_info.dart';
import 'package:osama_marble/features/contact/domain/repositories/contact_repository.dart';

class ContactRepositoryImpl implements ContactRepository {
  const ContactRepositoryImpl();

  @override
  ContactInfo load() => const ContactInfo(
        whatsapp: '+20 128 701 9667',
        phone: '+20 122 267 1898',
        address: 'الخليفة، السيدة عائشة، القاهرة',
        serviceOptions: [
          'توريد الرخام',
          'تركيب الرخام',
          'التشطيب والتلميع',
          'الاستشارات',
        ],
      );
}
