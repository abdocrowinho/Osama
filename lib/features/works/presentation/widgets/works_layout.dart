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
  if (count <= 0) {
    return WorksLayoutResult(
      worldWidth: windowWidth,
      worldHeight: windowHeight * 1.25,
      cardWidth: 118,
      cardHeight: 128,
      centers: const [],
      rotations: const [],
    );
  }
  final cardWidth = (windowWidth * .095).clamp(118.0, 175.0).toDouble();
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final colsByShape = (math.sqrt(count * windowWidth / windowHeight)).ceil();
  final maxCols = math.max(2, (windowWidth / (cardWidth * 1.3)).floor());
  final columns = math.min(colsByShape, maxCols);
  final rows = (count / columns).ceil();
  final worldWidth = windowWidth;
  final worldHeight = math.max(windowHeight * 1.25, rows * cardHeight * 1.5);
  final cellWidth = worldWidth / columns;
  final cellHeight = worldHeight / rows;
  final ax = math.max(0.0, (cellWidth - cardWidth * 1.15) / 2);
  final ay = math.max(0.0, (cellHeight - cardHeight * 1.2) / 2);
  final centers = <WorkPoint>[];
  final rotations = <double>[];
  for (var index = 0; index < count; index++) {
    final row = index ~/ columns;
    final logicalColumn = index % columns;
    final column = row.isEven ? logicalColumn : columns - 1 - logicalColumn;
    centers.add(WorkPoint(
      cellWidth * (column + .5) + _signedHash(index, 12.9898, 43758.5453) * ax,
      cellHeight * (row + .5) + _signedHash(index, 78.233, 12345.6789) * ay,
    ));
    rotations.add(workRotation(index, mobile: false));
  }
  return WorksLayoutResult(
    worldWidth: worldWidth,
    worldHeight: worldHeight,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: rotations,
  );
}

WorksLayoutResult mobileWorksLayout({
  required int count,
  required double windowWidth,
  required double windowHeight,
}) {
  final cardWidth = windowWidth * .56;
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final centers = <WorkPoint>[];
  final rotations = <double>[];
  for (var index = 0; index < count; index++) {
    centers.add(WorkPoint(
      index.isOdd ? windowWidth * 1.12 : windowWidth * .42,
      windowHeight * .38 + index * windowHeight * .42,
    ));
    rotations.add(workRotation(index, mobile: true));
  }
  return WorksLayoutResult(
    worldWidth: windowWidth * 1.55,
    worldHeight: windowHeight * .32 + count * windowHeight * .42,
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: rotations,
  );
}

double clamp01(double value) => value.clamp(0.0, 1.0).toDouble();

double ease(double value) {
  final t = clamp01(value);
  return t < .5
      ? 4 * t * t * t
      : 1 - math.pow(-2 * t + 2, 3) / 2;
}

double lerp(double a, double b, double t) => a + (b - a) * t;

WorksLayoutResult mobileStaticWorksLayout({
  required int count,
  required double windowWidth,
}) {
  final cardWidth = windowWidth * .56;
  final cardHeight = (cardWidth - 12) / 1.18 + 28;
  final centers = <WorkPoint>[];
  final rotations = <double>[];
  for (var index = 0; index < count; index++) {
    centers.add(WorkPoint(
      index.isOdd ? windowWidth * .7 : windowWidth * .3,
      cardHeight * .72 + index * cardHeight * 1.35,
    ));
    rotations.add(workRotation(index, mobile: true));
  }
  return WorksLayoutResult(
    worldWidth: windowWidth,
    worldHeight: count == 0 ? 0 : cardHeight * (count * 1.35 + .25),
    cardWidth: cardWidth,
    cardHeight: cardHeight,
    centers: centers,
    rotations: rotations,
  );
}
