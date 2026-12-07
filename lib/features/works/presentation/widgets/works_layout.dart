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
  final cardWidth = (windowWidth * .095).clamp(118.0, 175.0).toDouble();
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  if (count <= 0) {
    return _emptyDesktopLayout(windowWidth, windowHeight, cardWidth, cardHeight);
  }
  final columns = _desktopColumns(count, windowWidth, windowHeight, cardWidth);
  final rows = (count / columns).ceil();
  final worldHeight =
      math.max(windowHeight * 1.25, rows * cardHeight * 1.5).toDouble();
  final centers = _desktopCenters(
    count, columns, windowWidth, worldHeight, cardWidth, cardHeight,
  );
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: worldHeight,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: List.generate(count, (index) => workRotation(index, mobile: false)),
  );
}

WorksLayoutResult _emptyDesktopLayout(
  double width,
  double height,
  double cardWidth,
  double cardHeight,
) =>
    WorksLayoutResult(
      worldWidth: width,
      worldHeight: height * 1.25,
      cardWidth: cardWidth,
      cardHeight: cardHeight,
      centers: const [],
      rotations: const [],
    );

int _desktopColumns(
  int count,
  double width,
  double height,
  double cardWidth,
) {
  final shapeColumns = (math.sqrt(count * width / height)).ceil();
  final maxColumns =
      math.max(2, (width / (cardWidth * 1.3)).floor()).toInt();
  return math.min(shapeColumns, maxColumns).toInt();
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
  final jitterX =
      math.max(0.0, (cellWidth - cardWidth * 1.15) / 2).toDouble();
  final jitterY =
      math.max(0.0, (cellHeight - cardHeight * 1.2) / 2).toDouble();
  return List.generate(count, (index) {
    final row = index ~/ columns;
    final logicalColumn = index % columns;
    final column = row.isEven ? logicalColumn : columns - 1 - logicalColumn;
    return WorkPoint(
      cellWidth * (column + .5) +
          _signedHash(index, 12.9898, 43758.5453) * jitterX,
      cellHeight * (row + .5) +
          _signedHash(index, 78.233, 12345.6789) * jitterY,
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
