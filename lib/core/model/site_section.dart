/// Sections of the one-page site, in page order.
enum SiteSection {
  home('الرئيسية'),
  about('من نحن'),
  services('خدماتنا'),
  works('أعمالنا'),
  behindScenes('خلف الكواليس'),
  process('طريقة العمل'),
  pricing('الأسعار'),
  marbleCatalog('كتالوج الرخام'),
  contact('تواصل معنا');

  const SiteSection(this.title);
  final String title;

  /// Sections shown as links in the navigation bar.
  static const navigation = [home, about, services, works, behindScenes, marbleCatalog, contact];
}
