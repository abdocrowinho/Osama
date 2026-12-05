// A published price line. The list is empty until real prices are supplied.
import 'package:equatable/equatable.dart';

class PriceItem extends Equatable {
  const PriceItem({required this.title, required this.value});

  final String title;
  final String value;

  @override
  List<Object?> get props => [title, value];
}
