abstract final class Assets {
  static const heroVideo = 'assets/videos/hero.mp4';
  static const heroPoster = 'assets/images/hero_poster.jpg';
  static const showcaseVideo = 'assets/videos/showcase.mp4';
  static const showcasePoster = 'assets/images/showcase_poster.jpg';

  static String work(int number) =>
      'assets/images/work_${number.toString().padLeft(2, '0')}.jpg';
}
