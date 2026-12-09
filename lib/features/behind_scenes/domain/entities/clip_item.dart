// One behind-the-scenes clip: the short film, its poster frame and its length.
class ClipItem {
  const ClipItem({
    required this.number,
    required this.seconds,
    required this.videoUrl,
    required this.posterUrl,
    this.title,
  });

  /// The clip's place in the list, from the endpoint's sort order.
  final int number;

  final double seconds;
  final String videoUrl;

  /// The hosted poster frame, fetched only when the tile scrolls into view.
  final String posterUrl;

  /// The caption the workshop gave this clip; null until one is written, and
  /// the tile falls back to its number.
  final String? title;
}
