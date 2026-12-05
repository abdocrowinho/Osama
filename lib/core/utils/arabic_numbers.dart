// Formats counters with Arabic-Indic digits to match the page language.
String arabicNumber(int value, {int pad = 2}) {
  const digits = '٠١٢٣٤٥٦٧٨٩';
  return value
      .toString()
      .padLeft(pad, '0')
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}
