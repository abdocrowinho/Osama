// One service the business offers, with a photo number from the works set.
import 'package:equatable/equatable.dart';

class ServiceItem extends Equatable {
  const ServiceItem({
    required this.title,
    required this.description,
    required this.photoNumber,
  });

  final String title;
  final String description;
  final int photoNumber;

  @override
  List<Object?> get props => [title, description, photoNumber];
}
