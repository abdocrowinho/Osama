// Real contact details. A null field means "not supplied yet".
import 'package:equatable/equatable.dart';

class ContactInfo extends Equatable {
  const ContactInfo({
    this.whatsapp,
    this.phone,
    this.address,
    this.mapUrl,
    this.serviceOptions = const [],
  });

  final String? whatsapp;
  final String? phone;
  final String? address;
  final String? mapUrl;
  final List<String> serviceOptions;

  @override
  List<Object?> get props => [whatsapp, phone, address, mapUrl, serviceOptions];
}
