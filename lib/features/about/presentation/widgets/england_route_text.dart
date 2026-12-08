import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

/// Paints the England route caption.
///
/// Desktop/web: every letter is drawn on its own along the route curve, the
/// same look as the approved SVG `textPath` demo. Each letter is shaped with
/// zero-width joiners so it keeps its correct Arabic form (initial / medial /
/// final) without relying on selection boxes or clipping.
///
/// Mobile: the route runs top-to-bottom, so the caption becomes a column of
/// words beside the route that reveals word by word as the plane passes.
///
/// All TextPainters are built once per colour set and reused on every frame.
class EnglandRouteText {
  EnglandRouteText({List<int> redIndices = const [1, 2, 3]})
      : redIndices = List<int>.unmodifiable(redIndices);

  static const String _sourceText =
      'من السيدة عائشة لمدينة مانشستر في إنجلترا';
  static const Color _red = Color(0xFFE5253A);

  // Words (by index in `_sourceText`) painted in the accent colour.
  static const Set<int> _accentWords = {0, 1, 2, 4};
  static const int _redWord = 6; // إنجلترا

  static const List<List<_Segment>> _mobileLines = [
    [_Segment('من', accent: true)],
    [_Segment('السيدة', accent: true)],
    [_Segment('عائشة', accent: true)],
    [_Segment('لمدينة')],
    [_Segment('مانشستر', accent: true)],
    [_Segment('في')],
    [_Segment('إنجلترا', red: true)],
  ];
  static const double _stackClearance = 40; // keeps the column off the flag
  static const double _stackGap = 4;
  static const double _desktopFontSize = 24;
  static const double _mobileFontSize = 20;
  static const double _stackStart = .24; // route progress when word 0 appears
  static const double _stackStep = .08; // delay between words
  static const double _stackSpan = .16; // fade/slide time of each word

  final List<int> redIndices;

  _CurvedLayout? _curved;
  _StackedLayout? _stacked;
  _Palette? _palette;

  void paint(
    Canvas canvas,
    PathMetric metric, {
    required double progress,
    required bool mobile,
    required Color accent,
    required Color ink,
    required Color outline,
    required double boundsHeight,
  }) {
    if (metric.length <= 0) return;
    final value = progress.clamp(0.0, 1.0).toDouble();

    final palette = _Palette(accent, ink, outline);
    if (_palette != palette) {
      _palette = palette;
      _curved = null;
      _stacked = null;
    }

    if (mobile) {
      _paintStacked(canvas, metric, _stackedLayout(palette), value, boundsHeight);
      return;
    }
    if (value < .45) return;

    final opacity = ((value - .45) / (.8 - .45)).clamp(0.0, 1.0).toDouble();
    final fading = opacity < 1;
    if (fading) {
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }
    _paintCurved(canvas, metric, _curvedLayout(palette), offset: 16);
    if (fading) canvas.restore();
  }

  _CurvedLayout _curvedLayout(_Palette palette) => _curved ??= _CurvedLayout(
        text: _sourceText,
        fontSize: _desktopFontSize,
        palette: palette,
        accentWords: _accentWords,
        redWord: _redWord,
        redIndices: redIndices.toSet(),
        tracking: _desktopFontSize * .2,
      );

  _StackedLayout _stackedLayout(_Palette palette) =>
      _stacked ??= _StackedLayout(
        lines: _mobileLines,
        fontSize: _mobileFontSize,
        gap: _stackGap,
        redIndices: redIndices.toSet(),
        palette: palette,
      );

  // ───────────────────────── desktop / web ─────────────────────────

  void _paintCurved(
    Canvas canvas,
    PathMetric metric,
    _CurvedLayout layout, {
    required double offset,
  }) =>
      _paintAlongPath(canvas, metric, layout, offset: offset);

  // ─────────────────────────── mobile ───────────────────────────

  void _paintStacked(
    Canvas canvas,
    PathMetric metric,
    _StackedLayout layout,
    double progress,
    double boundsHeight,
  ) {
    final length = metric.length;
    if (length <= 0) return;
    final count = layout.rows.length;

    for (var i = 0; i < count; i++) {
      final row = layout.rows[i];
      final raw = ((progress - (_stackStart + i * _stackStep)) / _stackSpan)
          .clamp(0.0, 1.0)
          .toDouble();
      if (raw <= 0) continue;
      final t = Curves.easeOutCubic.transform(raw);

      // Each word rides its own point on the route, offset along the normal so
      // the column bends with the curve instead of standing straight beside it.
      final fraction = count == 1 ? .4 : .05 + .73 * i / (count - 1);
      final tangent = metric.getTangentForOffset(length * fraction);
      if (tangent == null) continue;

      final angle = math.atan2(tangent.vector.dy, tangent.vector.dx);
      final normal = Offset(math.sin(angle), -math.cos(angle));
      final anchor = tangent.position + normal * _stackClearance;

      canvas.save();
      canvas.translate(anchor.dx - 16 * (1 - t), anchor.dy + 14 * (1 - t));
      canvas.rotate(angle - math.pi / 2);
      final fading = t < 1;
      if (fading) {
        canvas.saveLayer(
          Rect.fromCenter(
            center: Offset.zero,
            width: row.width + 28,
            height: row.height + 36,
          ),
          Paint()..color = Colors.white.withValues(alpha: t),
        );
      }
      for (final glyph in row.layout.glyphs) {
        final px = glyph.center - row.width / 2;
        final py = row.height / 2 - glyph.baseline;
        glyph.outline.paint(canvas, Offset(px, py));
        glyph.fill.paint(canvas, Offset(px, py));
      }
      if (fading) canvas.restore();
      canvas.restore();
    }
  }
}

// ── shared painting helpers ─────────────────────────────────────────

/// Draws a sliced layout along the route, one glyph per point on the curve,
/// each rotated to the tangent so the letters follow the path.
void _paintAlongPath(
  Canvas canvas,
  PathMetric metric,
  _CurvedLayout layout, {
  required double offset,
  double centerFraction = .5,
}) {
  final length = metric.length;
  final probe = metric.getTangentForOffset(length / 2);
  if (probe == null) return;

  // The sentence must read left-to-right on screen. The route runs from the
  // About card (right) to England (left), so walk it from its left end.
  final reversed = probe.vector.dx < 0;
  final start = (length - layout.width) * centerFraction;

  for (final glyph in layout.glyphs) {
    final along = start + glyph.center;
    final distance = reversed ? length - along : along;
    if (distance < 0 || distance > length) continue;

    final tangent = metric.getTangentForOffset(distance);
    if (tangent == null) continue;

    // Screen angle computed from the vector (Tangent.angle has the opposite
    // sign convention to Canvas.rotate).
    var angle = math.atan2(tangent.vector.dy, tangent.vector.dx);
    if (reversed) angle += math.pi;

    final normal = Offset(math.sin(angle), -math.cos(angle));
    final position = tangent.position + normal * offset;

    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);
    final origin = Offset(-glyph.width / 2, -layout.baseline);
    glyph.outline.paint(canvas, origin);
    glyph.fill.paint(canvas, origin);
    canvas.restore();
  }
}

/// Draws a sliced layout as one horizontal row pinned to a point on the route,
/// leaning with the tangent the way the mobile words do.
void _paintRowAt(
  Canvas canvas,
  PathMetric metric,
  _CurvedLayout layout, {
  required double fraction,
  required double clearance,
}) {
  final tangent = metric.getTangentForOffset(metric.length * fraction);
  if (tangent == null) return;
  final angle = math.atan2(tangent.vector.dy, tangent.vector.dx);
  final normal = Offset(math.sin(angle), -math.cos(angle));
  final anchor = tangent.position + normal * clearance;

  canvas.save();
  canvas.translate(anchor.dx, anchor.dy);
  canvas.rotate(angle - math.pi / 2);
  for (final glyph in layout.glyphs) {
    final px = glyph.center - layout.width / 2;
    final py = layout.height / 2 - glyph.baseline;
    glyph.outline.paint(canvas, Offset(px, py));
    glyph.fill.paint(canvas, Offset(px, py));
  }
  canvas.restore();
}

/// The year ١٩٩٧, one character per box, laid along a semicircle that opens
/// towards the route and turned as a group, sitting below the route's midpoint.
class EnglandRouteYear {
  EnglandRouteYear({this.text = '١٩٩٧'});

  final String text;

  static const Color _red = Color(0xFFE5253A);

  List<_CurvedLayout>? _digits;
  _Palette? _palette;

  void paint(
    Canvas canvas,
    PathMetric metric, {
    required double progress,
    required bool mobile,
    required Color color,
    required Color outline,
  }) {
    if (metric.length <= 0) return;
    final value = progress.clamp(0.0, 1.0).toDouble();
    if (value < .34) return;

    final palette = _Palette(color, color, outline);
    if (_palette != palette) {
      _palette = palette;
      _digits = null;
    }

    final size = mobile ? 26.0 : 32.0;
    final digits = _digits ??= [
      for (final ch in text.split(''))
        _CurvedLayout(
          text: ch,
          fontSize: size,
          palette: palette,
          accentWords: const {0},
          redWord: -1,
          redIndices: const <int>{},
          color: _red,
        ),
    ];

    final tangent = metric.getTangentForOffset(metric.length * .5);
    if (tangent == null) return;

    // Below the line on desktop, on the far side of the vertical route on
    // mobile: either way, away from the caption's side.
    final away = mobile ? const Offset(-1, 0) : const Offset(0, 1);
    final anchor = tangent.position + away * (mobile ? 34 : 44);

    final opacity = ((value - .34) / .4).clamp(0.0, 1.0).toDouble();
    final fading = opacity < 1;
    if (fading) {
      canvas.saveLayer(
        null,
        Paint()..color = Colors.white.withValues(alpha: opacity),
      );
    }

    // One box per digit, set along a half circle whose opening faces the
    // route: the middle box sits deepest, the two ends curl back towards the
    // line. The group is turned as a whole.
    final radius = mobile ? 34.0 : 46.0;
    // The row of boxes runs across the arc, so it turns with the route: left
    // to right under a flat route, top to bottom beside a vertical one.
    final chord = Offset(away.dy, -away.dx);
    final count = digits.length;
    for (var i = 0; i < count; i++) {
      final phi = math.pi - math.pi * i / (count - 1);
      final box = digits[i];
      final point = anchor +
          chord * (radius * math.cos(phi)) +
          away * (radius * math.sin(phi));
      canvas.save();
      canvas.translate(point.dx, point.dy);
      final origin = Offset(-box.width / 2, -box.height / 2);
      box.glyphs.first.outline.paint(canvas, origin);
      box.glyphs.first.fill.paint(canvas, origin);
      canvas.restore();
    }
    if (fading) canvas.restore();
  }
}

@immutable
class _Palette {
  const _Palette(this.accent, this.ink, this.outline);

  final Color accent;
  final Color ink;
  final Color outline;

  @override
  bool operator ==(Object other) =>
      other is _Palette &&
      other.accent == accent &&
      other.ink == ink &&
      other.outline == outline;

  @override
  int get hashCode => Object.hash(accent, ink, outline);
}

Paint _strokePaint(Color color) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = 4
  ..strokeJoin = StrokeJoin.round
  ..color = color;

TextPainter _painter(String text, TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();

// ── per-letter layout (desktop / web) ───────────────────────────────

class _Glyph {
  _Glyph(this.fill, this.outline, {required this.startsWord});

  final TextPainter fill;
  final TextPainter outline;
  final bool startsWord;
  double center = 0; // x of the glyph centre, measured from the left edge
  double baseline = 0; // distance from the glyph top to its baseline

  double get width => fill.width;
}

class _CurvedLayout {
  _CurvedLayout({
    required String text,
    required double fontSize,
    required _Palette palette,
    required Set<int> accentWords,
    required int redWord,
    required Set<int> redIndices,
    this.tracking = 0,
    Color? color,
  }) {
    final stroke = _strokePaint(palette.outline);
    TextStyle style(Color color) =>
        TextStyle(fontFamily: 'Ruqaa', fontSize: fontSize, color: color);

    final words = text.split(' ');
    final built = <_Glyph>[]; // reading order: first glyph is the rightmost

    for (var w = 0; w < words.length; w++) {
      final word = words[w];
      for (var i = 0; i < word.length; i++) {
        final shaped = _shaped(word, i);
        final tint = color ??
            (w == redWord && redIndices.contains(i)
                ? EnglandRouteText._red
                : accentWords.contains(w)
                    ? palette.accent
                    : palette.ink);
        built.add(
          _Glyph(
            _painter(shaped, style(tint)),
            _painter(
              shaped,
              TextStyle(
                fontFamily: 'Ruqaa',
                fontSize: fontSize,
                foreground: stroke,
              ),
            ),
            startsWord: i == 0 && w > 0,
          ),
        );
      }
    }

    final gap = fontSize * .34;
    final gaps = words.length - 1;
    width = built.fold<double>(0, (sum, g) => sum + g.width) +
        gap * gaps +
        tracking * (built.length - 1);

    // Reading order runs right→left, so start at the right edge.
    var right = width;
    for (final glyph in built) {
      if (glyph.startsWord) right -= gap;
      glyph.center = right - glyph.width / 2;
      right -= glyph.width + tracking;
    }

    var tallest = 0.0;
    var deepest = 0.0;
    for (final glyph in built) {
      glyph.baseline =
          glyph.fill.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      tallest = math.max(tallest, glyph.fill.height);
      deepest = math.max(deepest, glyph.baseline);
    }

    glyphs = List<_Glyph>.unmodifiable(built);
    baseline = built.first.fill
        .computeDistanceToActualBaseline(TextBaseline.alphabetic);
    height = tallest;
    maxBaseline = deepest;
  }

  final double tracking;
  late final List<_Glyph> glyphs;
  late final double width;
  late final double baseline;
  late final double height;
  late final double maxBaseline;

  // Letters that never connect to the letter after them.
  static const _noJoinNext = {
    'ا', 'أ', 'إ', 'آ', 'د', 'ذ', 'ر', 'ز', 'و', 'ؤ', 'ة', 'ى', 'ء', //
  };

  static bool _joinsNext(String ch) => !_noJoinNext.contains(ch);

  /// Wraps a letter in zero-width joiners so it is drawn in the same
  /// contextual form it has inside the full word.
  static String _shaped(String word, int i) {
    final ch = word[i];
    final joinPrev = i > 0 && _joinsNext(word[i - 1]);
    final joinNext = i < word.length - 1 && _joinsNext(ch);
    return '${joinPrev ? '\u200D' : ''}$ch${joinNext ? '\u200D' : ''}';
  }
}

// ── stacked words (mobile) ──────────────────────────────────────────

class _Segment {
  const _Segment(this.text, {this.accent = false, this.red = false});

  final String text;
  final bool accent;
  final bool red;
}

class _StackedRow {
  const _StackedRow(this.layout, this.width, this.height, this.baseline);

  final _CurvedLayout layout;
  final double width;
  final double height;
  final double baseline;
}

/// One word per line, each word drawn letter by letter exactly like the
/// desktop caption, so the sliced look is the same on both.
class _StackedLayout {
  _StackedLayout({
    required List<List<_Segment>> lines,
    required double fontSize,
    required double gap,
    required Set<int> redIndices,
    required _Palette palette,
  }) : gap = gap {
    final rows = <_StackedRow>[];
    for (final line in lines) {
      final segment = line.first;
      final layout = _CurvedLayout(
        text: segment.text,
        fontSize: fontSize,
        palette: palette,
        accentWords: segment.accent ? const {0} : const <int>{},
        redWord: segment.red ? 0 : -1,
        redIndices: redIndices,
        tracking: fontSize * .2,
      );
      rows.add(
        _StackedRow(layout, layout.width, layout.height, layout.maxBaseline),
      );
    }

    this.rows = List<_StackedRow>.unmodifiable(rows);
    width = rows.fold<double>(0, (m, r) => math.max(m, r.width));
    height = rows.fold<double>(0, (sum, r) => sum + r.height) +
        gap * (rows.length - 1);
  }

  final double gap;
  late final List<_StackedRow> rows;
  late final double width;
  late final double height;
}
