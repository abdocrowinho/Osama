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
    required this.cardWidth,
    required this.cardHeight,
    required this.centers,
    required this.rotations,
    this.heights = const [],
    this.widths = const [],
  });

  final double worldWidth;
  final double worldHeight;
  final double cardWidth;
  final double cardHeight;
  final List<WorkPoint> centers;
  final List<double> rotations;

  /// Per-card box size. Empty means every card uses [cardWidth]/[cardHeight];
  /// a card that takes a photo's own proportions is taller than the rest.
  final List<double> heights;
  final List<double> widths;
}

const workRotations = <double>[
  -6, 5, -4, 6, -7, 4, -5, 7, -4, 6, -6, 5, -5, -3,
];

double _frac(double value) => value - value.truncateToDouble();

double _signedHash(int index, double frequency, double multiplier) =>
    _frac(math.sin(index * frequency) * multiplier);

double workRotation(int index, {required bool mobile}) =>
    mobile ? (index.isEven ? -5 : 5) : workRotations[index % workRotations.length];

WorksLayoutResult desktopWorksLayout({
  required int count,
  required double windowWidth,
  required double windowHeight,
  List<double>? itemHeights,
  List<double>? itemWidths,
}) {
  if (count <= 0) {
    return _emptyDesktopLayout(windowWidth, windowHeight);
  }
  final columns = _desktopColumns(count, windowWidth, windowHeight);
  final rows = (count / columns).ceil();
  final cellWidth = windowWidth / columns;
  final cellHeight = windowHeight / rows;
  final cardWidth = _fitDesktopCardWidth(
    (windowWidth * .095).clamp(118.0, 175.0).toDouble(),
    cellWidth,
    cellHeight,
  );
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final heights = itemHeights != null && itemHeights.length == count
      ? itemHeights
      : List<double>.filled(count, cardHeight);
  final widths = itemWidths != null && itemWidths.length == count
      ? itemWidths
      : List<double>.filled(count, cardWidth);
  final centers = _desktopCenters(
    count,
    columns,
    windowWidth,
    windowHeight,
    heights,
    widths,
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: windowHeight,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: false)),
    heights: heights,
    widths: widths,
  );
}

WorksLayoutResult _emptyDesktopLayout(double width, double height) =>
    WorksLayoutResult(
      worldWidth: width,
      worldHeight: height,
      cardWidth: 0,
      cardHeight: 0,
      centers: const [],
      rotations: const [],
    );

int _desktopColumns(int count, double width, double height) =>
    math.min(
      count,
      math.max(1, (math.sqrt(count * width / height)).ceil()),
    ).toInt();

double _fitDesktopCardWidth(
  double preferred,
  double cellWidth,
  double cellHeight,
) {
  if (_fitsDesktopCard(preferred, cellWidth, cellHeight)) return preferred;
  var low = 1.0;
  var high = preferred;
  for (var step = 0; step < 32; step++) {
    final middle = (low + high) / 2;
    if (_fitsDesktopCard(middle, cellWidth, cellHeight)) {
      low = middle;
    } else {
      high = middle;
    }
  }
  return low;
}

bool _fitsDesktopCard(double width, double cellWidth, double cellHeight) {
  final height = (width - 12) / 1.18 + 28;
  final radians = 7 * math.pi / 180;
  final rotatedWidth = width * math.cos(radians) +
      height * math.sin(radians);
  final pinExtent = math.max(6.0, width * math.sin(radians) / 2);
  final rotatedHeight = pinExtent + height * math.cos(radians) +
      width * math.sin(radians) / 2;
  return rotatedWidth <= cellWidth * .94 &&
      rotatedHeight <= cellHeight * .94;
}

List<WorkPoint> _desktopCenters(
  int count,
  int columns,
  double worldWidth,
  double worldHeight,
  List<double> heights,
  List<double> widths,
) {
  final rows = (count / columns).ceil();
  final cellWidth = worldWidth / columns;
  final cellHeight = worldHeight / rows;
  return List.generate(count, (index) {
    final row = index ~/ columns;
    final logicalColumn = index % columns;
    final column = row.isEven ? logicalColumn : columns - 1 - logicalColumn;
    final radians = workRotation(index, mobile: false).abs() * math.pi / 180;
    final cardWidth = widths[index];
    final cardHeight = heights[index];
    final rotatedWidth = cardWidth * math.cos(radians) +
        cardHeight * math.sin(radians);
    final pinExtent = math.max(6.0, cardWidth * math.sin(radians) / 2).toDouble();
    final bottomExtent = cardHeight * math.cos(radians) +
        cardWidth * math.sin(radians) / 2;
    final rotatedHeight = pinExtent + bottomExtent;
    final horizontalSlack = math.max(0.0, cellWidth - rotatedWidth).toDouble();
    final verticalSlack = math.max(0.0, cellHeight - rotatedHeight).toDouble();
    final anchorOffset = (cardHeight + pinExtent - bottomExtent) / 2;
    final anchorOffsetX = cardHeight * math.sin(
      workRotation(index, mobile: false) * math.pi / 180,
    ) / 2;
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
  required double windowWidth,
  required double windowHeight,
}) {
  final cardWidth = windowWidth * .56;
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final centers = List.generate(
    count,
    (index) => WorkPoint(
      index.isOdd ? windowWidth * 1.12 : windowWidth * .42,
      windowHeight * .38 + index * windowHeight * .42,
    ),
  );
  return WorksLayoutResult(
    worldWidth: windowWidth * 1.55,
    worldHeight: windowHeight * .32 + count * windowHeight * .42,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: true)),
  );
}

WorksLayoutResult mobileStaticWorksLayout({
  required int count,
  required double windowWidth,
}) {
  final cardWidth = windowWidth * .56;
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final centers = List.generate(
    count,
    (index) => WorkPoint(
      index.isOdd ? windowWidth * .69 : windowWidth * .31,
      cardHeight * .72 + index * cardHeight * 1.35,
    ),
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: count == 0 ? 0 : cardHeight * (count * 1.35 + .25),
    cardWidth: cardWidth,
    cardHeight: cardHeight,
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