// A lazily fetched piece of a grouped behind-the-scenes clip.
class ClipPart {
  const ClipPart({
    required this.videoUrl,
    required this.seconds,
    required this.position,
    required this.isLast,
    this.offsetInPart = 0,
    this.startSeconds = 0,
  });

  final String videoUrl;
  final double seconds;
  final int position;
  final bool isLast;
  final double offsetInPart;
  final double startSeconds;
}

class ClipItem {
  const ClipItem({
    required this.number,
    required this.seconds,
    required this.videoUrl,
    required this.posterUrl,
    this.title,
    this.groupId,
    this.partCount,
  });

  final int number;
  final double seconds;
  final String videoUrl;
  final String posterUrl;
  final String? title;
  final String? groupId;
  final int? partCount;

  bool get isGroup => groupId != null && (partCount ?? 0) > 0;

  String? get fallbackVideoUrl {
    const newHost = 'osama-media-v2.pages.dev';
    const oldHost = 'osama-media.pages.dev';
    if (!videoUrl.contains(newHost)) return null;
    return videoUrl.replaceFirst(newHost, oldHost);
  }
}
