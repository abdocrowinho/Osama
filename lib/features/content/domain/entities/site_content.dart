// Everything the static sections show, gathered in one immutable value.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/content/domain/entities/price_item.dart';
import 'package:osama_marble/features/content/domain/entities/process_step.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';

class SiteContent extends Equatable {
  const SiteContent({
    required this.services,
    required this.scope,
    required this.steps,
    required this.prices,
  });

  const SiteContent.empty()
      : services = const [],
        scope = const [],
        steps = const [],
        prices = const [];

  final List<ServiceItem> services;
  final List<String> scope;
  final List<ProcessStep> steps;
  final List<PriceItem> prices;

  @override
  List<Object?> get props => [services, scope, steps, prices];
}
