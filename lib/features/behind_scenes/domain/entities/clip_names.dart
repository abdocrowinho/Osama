// The names of the clips, written from what each film actually shows: the work
// going on, the stone, the room it is in.
//
// A clip's caption comes from the endpoint's `title_ar`. These names fill in
// for the clips that have no caption yet, so the wall reads a name instead of
// a number. A caption written later on the endpoint wins over the name here.
class ClipNames {
  ClipNames._();

  static const Map<int, String> _byNumber = {
    1: 'حمام رخام كامل',
    2: 'غرفة رخام بنافذة خشب',
    3: 'أرضية رخام للممر',
    4: 'تركيب رخام وردي',
    5: 'ميدالية رخام مع رف',
    6: 'تشطيب حيطة بميدالية',
    7: 'أرضية رخام للصالة',
    8: 'رخام أخضر',
    9: 'رخام عسلي مضاء',
    10: 'قوس رخام منقوش',
    11: 'سطح مطبخ أونيكس',
    12: 'مطبخ رخام أبيض',
    13: 'واجهة حوش رخام',
    14: 'واجهة حجر طبيعي',
    15: 'جدار رخام وردي',
    16: 'درج رخام منحني',
    17: 'ممر رخام وردي',
    18: 'شرفة رخام بيج',
    19: 'سلم حلزوني رخام',
    20: 'تركيب درج رخام',
    21: 'حمام بميدالية رخام',
    22: 'دش رخام بخزانة',
    23: 'دش رخام أبيض',
  };

  /// The name written for the clip in [number]'s place, or null when this clip
  /// has none and the tile falls back to the number.
  static String? of(int number) => _byNumber[number];
}
