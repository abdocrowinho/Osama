abstract final class Assets {
  static const heroVideo = 'assets/videos/hero.mp4';
  static const heroPoster = 'assets/images/webp/hero_poster.webp';
  static const showcaseVideo = 'assets/videos/showcase.mp4';
  static const showcasePoster = 'assets/images/webp/showcase_poster.webp';

  static String work(int number) =>
      'assets/images/webp/work_${number.toString().padLeft(2, '0')}.webp';
}
