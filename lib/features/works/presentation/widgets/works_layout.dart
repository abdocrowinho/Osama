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
  });

  final double worldWidth;
  final double worldHeight;
  final double cardWidth;
  final double cardHeight;
  final List<WorkPoint> centers;
  final List<double> rotations;
}

const workRotations = <double>[
  -6, 5, -4, 6, -7, 4, -5, 7, -4, 6, -6, 5, -5, -3,
];

/// Height the shared hanging card actually draws at a given width: 12 px of
/// padding above and below, a 5:4 media window inset by that padding, and the
/// 34 px caption strip. The layout reserves exactly this, so a card fills its
/// slot and the connecting threads land on the card edge.
double polaroidCardHeight(double cardWidth) => cardWidth * .8 + 38.8;

/// Desktop cards are drawn well above the base size: 4/3 over the original
/// card, then another 30% on top of that at his word.
const double _desktopCardScale = 4 / 3 * 1.3;

/// Cards per row on a desktop grid.
const int desktopCardsPerRow = 4;

double _frac(double value) => value - value.truncateToDouble();

double _signedHash(int index, double frequency, double multiplier) =>
    _frac(math.sin(index * frequency) * multiplier);

double workRotation(int index, {required bool mobile}) =>
    mobile ? (index.isEven ? -5 : 5) : workRotations[index % workRotations.length];

WorksLayoutResult desktopWorksLayout({
  required int count,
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
  final cardWidth = _fitDesktopCardWidth(
    ((windowWidth * .095).clamp(118.0, 175.0) * _desktopCardScale).toDouble(),
    cellWidth,
    cellHeight,
  );
  final cardHeight = polaroidCardHeight(cardWidth);
  final centers = _desktopCenters(
    count,
    columns,
    windowWidth,
    windowHeight,
    cardWidth,
    cardHeight,
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: windowHeight,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: false)),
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

/// Desktop grids run four cards to a row, at his word, however many items
/// there are: the row count follows from that.
int _desktopColumns(int count, double width, double height) =>
    math.min(count, desktopCardsPerRow);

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
  final height = polaroidCardHeight(width);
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
  double cardWidth,
  double cardHeight,
) {
  final rows = (count / columns).ceil();
  final cellWidth = worldWidth / columns;
  final cellHeight = worldHeight / rows;
  return List.generate(count, (index) {
    final row = index ~/ columns;
    final logicalColumn = index % columns;
    final column = row.isEven ? logicalColumn : columns - 1 - logicalColumn;
    final radians = workRotation(index, mobile: false).abs() * math.pi / 180;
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
      windowWidth / 2,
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