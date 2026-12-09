// One finished-work photo. Titles describe what is visible, nothing more.
import 'package:equatable/equatable.dart';

class WorkItem extends Equatable {
  const WorkItem({
    required this.number,
    required this.title,
    required this.aspectRatio,
    this.imageUrl,
    this.containPhoto = false,
  });

  final int number;
  final String title;

  /// Real proportions of the photo (width / height).
  final double aspectRatio;

  /// Public address of the photo in the works bucket, as the endpoint gave it.
  /// Null until the endpoint (or the cache) answers, and then the card falls
  /// back to the bundled asset of the same number.
  final String? imageUrl;

  /// Show the whole photo inside the shared card frame instead of filling it.
  /// The empty sides are painted with the polaroid's own paper colour.
  final bool containPhoto;

  @override
  List<Object?> get props => [number, title, aspectRatio, imageUrl, containPhoto];
}
