import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';

/// The ten behind-the-scenes clips cut from his workshop footage, hosted in
/// the public `bts-videos` bucket of the project the marble catalogue already
/// talks to. Clip and poster share a number: bts-01.mp4 / bts-01.jpg.
class ClipRepositoryImpl {
  const ClipRepositoryImpl();

  static const base =
      'https://pffnxgtxffjxhvocdfsw.supabase.co/storage/v1/object/public/bts-videos';

  List<ClipItem> load() => const [
        ClipItem(
          number: 1,
          seconds: 22.1,
          videoUrl: '$base/bts-01.mp4',
          posterUrl: '$base/bts-01.jpg',
        ),
        ClipItem(
          number: 2,
          seconds: 18.1,
          videoUrl: '$base/bts-02.mp4',
          posterUrl: '$base/bts-02.jpg',
        ),
        ClipItem(
          number: 3,
          seconds: 22.1,
          videoUrl: '$base/bts-03.mp4',
          posterUrl: '$base/bts-03.jpg',
        ),
        ClipItem(
          number: 4,
          seconds: 22.1,
          videoUrl: '$base/bts-04.mp4',
          posterUrl: '$base/bts-04.jpg',
        ),
        ClipItem(
          number: 5,
          seconds: 22.1,
          videoUrl: '$base/bts-05.mp4',
          posterUrl: '$base/bts-05.jpg',
        ),
        ClipItem(
          number: 6,
          seconds: 22.1,
          videoUrl: '$base/bts-06.mp4',
          posterUrl: '$base/bts-06.jpg',
        ),
        ClipItem(
          number: 7,
          seconds: 22.1,
          videoUrl: '$base/bts-07.mp4',
          posterUrl: '$base/bts-07.jpg',
        ),
        ClipItem(
          number: 8,
          seconds: 40.0,
          videoUrl: '$base/bts-08.mp4',
          posterUrl: '$base/bts-08.jpg',
        ),
        ClipItem(
          number: 9,
          seconds: 20.1,
          videoUrl: '$base/bts-09.mp4',
          posterUrl: '$base/bts-09.jpg',
        ),
        ClipItem(
          number: 10,
          seconds: 20.1,
          videoUrl: '$base/bts-10.mp4',
          posterUrl: '$base/bts-10.jpg',
        ),
      ];
}
