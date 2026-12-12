// Where the site's media files are served from.
//
// Clips and images live on Cloudflare Pages, which mirrors the Supabase
// public storage path, so a rewrite only swaps the host and the file keeps
// the rest of its address. Both rewrites sit here so there is one place to
// change when a host moves again.
import 'package:osama_marble/core/network/api_config.dart';

class MediaHosts {
  MediaHosts._();

  /// The host the clip files are served from.
  static const clips = 'https://osama-media-v2.pages.dev';

  /// The older Pages host, still returned by `bts-list` and accepted here.
  static const _clipHosts = <String>[
    'https://osama-media-v2.pages.dev',
    'https://osama-media.pages.dev',
  ];

  /// The host the images are served from: works photos, marble cards and
  /// clip posters.
  static const images = 'https://osama-images.pages.dev';

  /// The Supabase project the media used to come from.
  static const supabase = 'https://pffnxgtxffjxhvocdfsw.supabase.co';

  /// A clip address, moved onto [clips] when it came from either Pages host.
  static String clipUrl(String url) {
    for (final host in _clipHosts) {
      if (url.startsWith(host)) return clips + url.substring(host.length);
    }
    return url;
  }

  /// An image address, moved onto [images] when it came from Supabase.
  /// Anything else is returned untouched.
  static String imageUrl(String url) {
    for (final host in _imageSourceHosts) {
      if (url.startsWith(host)) return images + url.substring(host.length);
    }
    return url;
  }

  /// [imageUrl] for a field that may be missing.
  static String? imageUrlOrNull(String? url) =>
      url == null ? null : imageUrl(url);

  static Iterable<String> get _imageSourceHosts sync* {
    yield supabase;
    final base = ApiConfig.baseUrl;
    if (base.isNotEmpty && base != supabase) yield base;
  }
}
