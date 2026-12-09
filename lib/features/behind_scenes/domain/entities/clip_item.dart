// One behind-the-scenes clip: the short film, its poster frame and its length.
class ClipItem {
  const ClipItem({
    required this.number,
    required this.seconds,
    required this.videoUrl,
    required this.posterAsset,
  });

  final int number;
  final double seconds;
  final String videoUrl;

  /// Local stand-in frame. Replaced by the hosted poster URL once the clips
  /// are published; until then the tile borrows a works photo.
  final String posterAsset;
}
