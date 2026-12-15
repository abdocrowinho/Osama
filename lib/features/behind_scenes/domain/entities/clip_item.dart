// One piece of a clip that is made of several films played back to back.
class ClipPart {
  const ClipPart({required this.videoUrl, required this.seconds});

  final String videoUrl;
  final double seconds;
}

// One behind-the-scenes clip: the short film, its poster frame and its length.
class ClipItem {
  const ClipItem({
    required this.number,
    required this.seconds,
    required this.videoUrl,
    required this.posterUrl,
    this.title,
    this.parts,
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

  /// Set when this item is several films joined: they play in this order and
  /// [seconds] is their sum. Null for an ordinary single clip.
  final List<ClipPart>? parts;

  /// The same clip on the previous media host, tried once when [videoUrl]
  /// fails. Null when this clip is not on the new host, so a caller can tell
  /// there is nothing to fall back to.
  String? get fallbackVideoUrl {
    const newHost = 'osama-media-v2.pages.dev';
    const oldHost = 'osama-media.pages.dev';
    if (!videoUrl.contains(newHost)) return null;
    return videoUrl.replaceFirst(newHost, oldHost);
  }
}
