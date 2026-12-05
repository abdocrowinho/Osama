// State of the static sections.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/content/domain/entities/site_content.dart';

class ContentState extends Equatable {
  const ContentState({this.content = const SiteContent.empty()});

  final SiteContent content;

  @override
  List<Object?> get props => [content];
}
