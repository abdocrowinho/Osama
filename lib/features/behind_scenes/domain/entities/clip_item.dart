// One behind-the-scenes clip: the short film, its poster frame and its length.
class ClipItem {
  const ClipItem({
    required this.number,
    required this.seconds,
    required this.videoUrl,
    required this.posterUrl,
  });

  final int number;
  final double seconds;
  final String videoUrl;

  /// The hosted poster frame, fetched only when the tile scrolls into view.
  final String posterUrl;
}
