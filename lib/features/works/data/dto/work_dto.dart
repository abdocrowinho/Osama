// One row of the `works-list` endpoint, as the function returns it.
import 'package:osama_marble/core/network/media_hosts.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorkDto {
  const WorkDto({
    required this.number,
    required this.title,
    required this.aspectRatio,
    required this.imageUrl,
    required this.containPhoto,
  });

  final int number;
  final String title;
  final double aspectRatio;
  final String imageUrl;
  final bool containPhoto;

  /// Null when the row cannot be drawn: no photo address or no number.
  static WorkDto? fromJson(Map<String, dynamic> json) {
    final url = (json['image_url'] as String?)?.trim() ?? '';
    final number = (json['number'] as num?)?.toInt();
    if (url.isEmpty || number == null) return null;
    final ratio = (json['aspect_ratio'] as num?)?.toDouble() ?? 1;
    return WorkDto(
      number: number,
      title: (json['title_ar'] as String?)?.trim() ?? '',
      aspectRatio: ratio > 0 ? ratio : 1,
      imageUrl: MediaHosts.imageUrl(url),
      containPhoto: json['contain_photo'] == true,
    );
  }

  WorkItem toEntity() => WorkItem(
        number: number,
        title: title,
        aspectRatio: aspectRatio,
        imageUrl: imageUrl,
        containPhoto: containPhoto,
      );
}
