// One finished-work photo. Titles describe what is visible, nothing more.
import 'package:equatable/equatable.dart';

class WorkItem extends Equatable {
  const WorkItem({
    required this.number,
    required this.title,
    required this.aspectRatio,
    this.containPhoto = false,
    this.frameAspect,
    this.cardScale = 1,
    this.photoInset = 6,
  });

  final int number;
  final String title;

  /// Real proportions of the photo (width / height).
  final double aspectRatio;

  /// Show the whole photo inside the shared card frame instead of filling it.
  /// The empty sides are painted with the polaroid's own paper colour.
  final bool containPhoto;

  /// Let the card take the photo's own proportions instead of the shared
  /// landscape frame, so the photo fills it edge to edge with no bands.
  final double? frameAspect;

  /// Multiplies the card width (a slightly wider card leaves a thin margin).
  final double cardScale;

  /// Paper margin between the card edge and the photo.
  final double photoInset;

  @override
  List<Object?> get props =>
      [number, title, aspectRatio, containPhoto, frameAspect, cardScale, photoInset];
}
