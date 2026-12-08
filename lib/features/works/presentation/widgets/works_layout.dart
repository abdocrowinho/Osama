import 'dart:math' as math;

class WorkPoint {
  const WorkPoint(this.x, this.y);
  final double x;
  final double y;
}

class WorksLayoutResult {
  const WorksLayoutResult({
    required this.worldWidth,
    required this.worldHeight,
    required this.cardWidths,
    required this.cardHeights,
    required this.centers,
    required this.rotations,
  });

  final double worldWidth;
  final double worldHeight;
  final List<double> cardWidths;
  final List<double> cardHeights;
  final List<WorkPoint> centers;
  final List<double> rotations;

  double get cardWidth =>
      cardWidths.isEmpty ? 0 : cardWidths.reduce((a, b) => a > b ? a : b);

  double get cardHeight =>
      cardHeights.isEmpty ? 0 : cardHeights.reduce((a, b) => a > b ? a : b);

  double widthAt(int index) =>
      index >= 0 && index < cardWidths.length ? cardWidths[index] : 0;

  double heightAt(int index) =>
      index >= 0 && index < cardHeights.length ? cardHeights[index] : 0;
}

const workRotations = <double>[
  -6, 5, -4, 6, -7, 4, -5, 7, -4, 6, -6, 5, -5, -3,
];

/// Polaroid padding: 6 around the photo, room for two caption lines under it.
const double workCardPadding = 40;
const double workPhotoInset = 12;

double _frac(double value) => value - value.truncateToDouble();

double _signedHash(int index, double frequency, double multiplier) =>
    _frac(math.sin(index * frequency) * multiplier);

double workRotation(int index, {required bool mobile}) =>
    mobile ? (index.isEven ? -5 : 5) : workRotations[index % workRotations.length];

/// Card size for a photo of [ratio] (width / height) holding [photoArea] px².
/// Portrait photos get a tall narrow card, landscape photos a wide short one,
/// and the photo fills its frame exactly, so nothing is cropped.
({double width, double height}) workCardSize(double ratio, double photoArea) {
  final safe = ratio.isFinite && ratio > 0 ? ratio : 1.18;
  final photoWidth = math.sqrt(photoArea * safe);
  return (
    width: photoWidth + workPhotoInset,
    height: photoWidth / safe + workCardPadding,
  );
}

List<double> _sizesFor(List<double> ratios, int count, double photoArea) =>
    List.generate(count, (index) {
      final ratio = index < ratios.length ? ratios[index] : 1.18;
      return workCardSize(ratio, photoArea).width;
    });

List<double> _heightsFor(List<double> ratios, int count, double photoArea) =>
    List.generate(count, (index) {
      final ratio = index < ratios.length ? ratios[index] : 1.18;
      return workCardSize(ratio, photoArea).height;
    });

WorksLayoutResult desktopWorksLayout({
  required int count,
  List<double> ratios = const [],
  required double windowWidth,
  required double windowHeight,
}) {
  if (count <= 0) {
    return _emptyDesktopLayout(windowWidth, windowHeight);
  }
  final columns = _desktopColumns(count, windowWidth, windowHeight);
  final rows = (count / columns).ceil();
  final cellWidth = windowWidth / columns;
  final cellHeight = windowHeight / rows;
  final baseWidth = (windowWidth * .095).clamp(118.0, 175.0).toDouble();
  final baseArea =
      (baseWidth - workPhotoInset) * (baseWidth - workPhotoInset) / 1.18;
  final area = baseArea * _fitScale(ratios, count, baseArea, cellWidth, cellHeight);
  final widths = _sizesFor(ratios, count, area);
  final heights = _heightsFor(ratios, count, area);
  final centers = _desktopCenters(
    count,
    columns,
    windowWidth,
    windowHeight,
    widths,
    heights,
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: windowHeight,
    cardWidths: widths,
    cardHeights: heights,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: false)),
  );
}

WorksLayoutResult _emptyDesktopLayout(double width, double height) =>
    WorksLayoutResult(
      worldWidth: width,
      worldHeight: height,
      cardWidths: const [],
      cardHeights: const [],
      centers: const [],
      rotations: const [],
    );

int _desktopColumns(int count, double width, double height) =>
    math.min(
      count,
      math.max(1, (math.sqrt(count * width / height)).ceil()),
    ).toInt();

/// Largest shrink factor (≤ 1) that keeps every card inside its grid cell.
double _fitScale(
  List<double> ratios,
  int count,
  double baseArea,
  double cellWidth,
  double cellHeight,
) {
  bool fits(double scale) {
    for (var index = 0; index < count; index++) {
      final ratio = index < ratios.length ? ratios[index] : 1.18;
      final card = workCardSize(ratio, baseArea * scale * scale);
      if (!_fitsCell(card.width, card.height, cellWidth, cellHeight)) {
        return false;
      }
    }
    return true;
  }

  if (fits(1)) return 1;
  var low = .2;
  var high = 1.0;
  for (var step = 0; step < 28; step++) {
    final middle = (low + high) / 2;
    if (fits(middle)) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return low;
}

bool _fitsCell(
  double width,
  double height,
  double cellWidth,
  double cellHeight,
) {
  final radians = 7 * math.pi / 180;
  final rotatedWidth = width * math.cos(radians) + height * math.sin(radians);
  final pinExtent = math.max(6.0, width * math.sin(radians) / 2);
  final rotatedHeight =
      pinExtent + height * math.cos(radians) + width * math.sin(radians) / 2;
  return rotatedWidth <= cellWidth * .94 && rotatedHeight <= cellHeight * .94;
}

List<WorkPoint> _desktopCenters(
  int count,
  int columns,
  double worldWidth,
  double worldHeight,
  List<double> cardWidths,
  List<double> cardHeights,
) {
  final rows = (count / columns).ceil();
  final cellWidth = worldWidth / columns;
  final cellHeight = worldHeight / rows;
  return List.generate(count, (index) {
    final row = index ~/ columns;
    final logicalColumn = index % columns;
    final column = row.isEven ? logicalColumn : columns - 1 - logicalColumn;
    final cardWidth = cardWidths[index];
    final cardHeight = cardHeights[index];
    final rotation = workRotation(index, mobile: false);
    final radians = rotation.abs() * math.pi / 180;
    final rotatedWidth =
        cardWidth * math.cos(radians) + cardHeight * math.sin(radians);
    final pinExtent = math.max(6.0, cardWidth * math.sin(radians) / 2).toDouble();
    final bottomExtent =
        cardHeight * math.cos(radians) + cardWidth * math.sin(radians) / 2;
    final rotatedHeight = pinExtent + bottomExtent;
    final horizontalSlack = math.max(0.0, cellWidth - rotatedWidth).toDouble();
    final verticalSlack = math.max(0.0, cellHeight - rotatedHeight).toDouble();
    final anchorOffset = (cardHeight + pinExtent - bottomExtent) / 2;
    final anchorOffsetX = cardHeight * math.sin(rotation * math.pi / 180) / 2;
    return WorkPoint(
      cellWidth * (column + .5) +
          anchorOffsetX +
          _signedHash(index, 12.9898, 43758.5453) * horizontalSlack / 2,
      cellHeight * (row + .5) +
          anchorOffset +
          _signedHash(index, 78.233, 12345.6789) * verticalSlack / 2,
    );
  });
}

WorksLayoutResult mobileWorksLayout({
  required int count,
  List<double> ratios = const [],
  required double windowWidth,
  required double windowHeight,
}) {
  final baseWidth = windowWidth * .56;
  final area =
      (baseWidth - workPhotoInset) * (baseWidth - workPhotoInset) / 1.18;
  final widths = _sizesFor(ratios, count, area);
  final heights = _heightsFor(ratios, count, area);
  final tallest = heights.isEmpty ? 0.0 : heights.reduce(math.max);
  final centers = List.generate(
    count,
    (index) => WorkPoint(
      index.isOdd ? windowWidth * 1.12 : windowWidth * .42,
      windowHeight * .38 + index * tallest * 1.45,
    ),
  );
  return WorksLayoutResult(
    worldWidth: windowWidth * 1.55,
    worldHeight: windowHeight * .32 + count * tallest * 1.45,
    cardWidths: widths,
    cardHeights: heights,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: true)),
  );
}

WorksLayoutResult mobileStaticWorksLayout({
  required int count,
  List<double> ratios = const [],
  required double windowWidth,
}) {
  final baseWidth = windowWidth * .56;
  final area =
      (baseWidth - workPhotoInset) * (baseWidth - workPhotoInset) / 1.18;
  final widths = _sizesFor(ratios, count, area);
  final heights = _heightsFor(ratios, count, area);
  final tallest = heights.isEmpty ? 0.0 : heights.reduce(math.max);
  final centers = List.generate(
    count,
    (index) => WorkPoint(
      index.isOdd ? windowWidth * .69 : windowWidth * .31,
      tallest * .72 + index * tallest * 1.35,
    ),
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: count == 0 ? 0 : tallest * (count * 1.35 + .25),
    cardWidths: widths,
    cardHeights: heights,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: true)),
  );
}

double clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

double ease(double value) {
  final t = clamp01(value);
  return t < .5
      ? 4 * t * t * t
      : (1 - math.pow(-2 * t + 2, 3) / 2).toDouble();
}

double lerp(double a, double b, double t) => a + (b - a) * t;
