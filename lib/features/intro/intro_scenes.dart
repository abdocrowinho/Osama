class IntroSceneData {
  const IntroSceneData({
    required this.tag,
    required this.title,
    required this.image,
    required this.description,
    this.highlight,
    this.secondaryImage,
    this.quote,
  });

  final String tag;
  final String title;
  final String image;
  final String description;
  final String? highlight;
  final String? secondaryImage;
  final String? quote;
}

const introScenes = <IntroSceneData>[
  IntroSceneData(
    tag: 'EXPERIENCE',
    title: 'خبرة أكثر من ',
    highlight: '40 سنة',
    image: 'assets/images/galaxy.png',
    description: 'أربعة عقود مع الحجر… نعرف كل عِرق وكل لون وكل قطعة.',
  ),
  IntroSceneData(
    tag: 'ALL SERVICES',
    title: 'كل خدمات الرخام',
    image: 'assets/images/glala.png',
    description: 'من أول الفكرة لحد آخر لمسة، في مكان واحد.',
  ),
  IntroSceneData(
    tag: 'INSTALLATION',
    title: 'تركيب',
    image: 'assets/images/indian_green.png',
    description: 'قياس دقيق، قص نظيف، وتثبيت يعيش سنين.',
  ),
  IntroSceneData(
    tag: 'FINISHING',
    title: 'تشطيب',
    image: 'assets/images/floor_polisher.png',
    description: 'جلخ وتلميع يطلّع روح الحجر.',
    quote: '«الرخام ما بيلمع بالصدفة… بيلمع بالصبر.»',
  ),
  IntroSceneData(
    tag: 'SUPPLY',
    title: 'توريد',
    image: 'assets/images/honey_onyx.png',
    description: 'أرقى الخامات من أوراقها الأولى، بجودة مضمونة.',
  ),
  IntroSceneData(
    tag: 'CONSULTING',
    title: 'إستشارات',
    image: 'assets/images/indian_green.png',
    secondaryImage: 'assets/images/calacatta.png',
    description: 'نختار معاك الخامة المناسبة للمكان والميزانية.',
  ),
];
