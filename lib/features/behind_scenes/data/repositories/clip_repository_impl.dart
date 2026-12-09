import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';

/// The ten behind-the-scenes clips cut from his workshop footage.
///
/// [placeholderBase] points at a host that does not resolve on purpose: the
/// clips are still being uploaded, and a real-looking URL here would let a
/// broken tile look like a working one. Swap the base for the public bucket
/// once the uploads land, and swap [ClipItem.posterAsset] for the hosted
/// poster frames.
class ClipRepositoryImpl {
  const ClipRepositoryImpl();

  static const placeholderBase = 'https://placeholder.invalid/marble-bts';

  List<ClipItem> load() => const [
        ClipItem(
          number: 1,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-01.mp4',
          posterAsset: 'assets/images/webp/work_04.webp',
        ),
        ClipItem(
          number: 2,
          seconds: 18.1,
          videoUrl: '$placeholderBase/bts-02.mp4',
          posterAsset: 'assets/images/webp/work_06.webp',
        ),
        ClipItem(
          number: 3,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-03.mp4',
          posterAsset: 'assets/images/webp/work_14.webp',
        ),
        ClipItem(
          number: 4,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-04.mp4',
          posterAsset: 'assets/images/webp/work_16.webp',
        ),
        ClipItem(
          number: 5,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-05.mp4',
          posterAsset: 'assets/images/webp/work_17.webp',
        ),
        ClipItem(
          number: 6,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-06.mp4',
          posterAsset: 'assets/images/webp/work_19.webp',
        ),
        ClipItem(
          number: 7,
          seconds: 22.1,
          videoUrl: '$placeholderBase/bts-07.mp4',
          posterAsset: 'assets/images/webp/work_20.webp',
        ),
        ClipItem(
          number: 8,
          seconds: 40.0,
          videoUrl: '$placeholderBase/bts-08.mp4',
          posterAsset: 'assets/images/webp/work_21.webp',
        ),
        ClipItem(
          number: 9,
          seconds: 20.1,
          videoUrl: '$placeholderBase/bts-09.mp4',
          posterAsset: 'assets/images/webp/work_22.webp',
        ),
        ClipItem(
          number: 10,
          seconds: 20.1,
          videoUrl: '$placeholderBase/bts-10.mp4',
          posterAsset: 'assets/images/webp/work_24.webp',
        ),
      ];
}
