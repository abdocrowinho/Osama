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
    [_Segment('ل'), _Segment('مانشستر', accent: true)],
  ];
  static const double _stackClearance = 34; // keeps the column off the flag
  static const double _stackGap = 2;
  static const double _stackStart = .35; // route progress when word 0 appears
  static const double _stackStep = .13; // delay between words
  static const double _stackSpan = .18; // fade/slide time of each word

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
      _paintStacked(canvas, metric, _stackedLayout(palette), value);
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
        fontSize: 22,
        palette: palette,
        accentWords: _accentWords,
        redWord: _redWord,
        redIndices: redIndices.toSet(),
      );

  _StackedLayout _stackedLayout(_Palette palette) =>
      _stacked ??= _StackedLayout(
        lines: _mobileLines,
        fontSize: 16,
        gap: _stackGap,
        palette: palette,
      );

  // ───────────────────────── desktop / web ─────────────────────────

  void _paintCurved(
    Canvas canvas,
    PathMetric metric,
    _CurvedLayout layout, {
    required double offset,
  }) {
    final length = metric.length;
    final probe = metric.getTangentForOffset(length / 2);
    if (probe == null) return;

    // The sentence must read left-to-right on screen. The route runs from the
    // About card (right) to England (left), so walk it from its left end.
    final reversed = probe.vector.dx < 0;
    final start = (length - layout.width) / 2;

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

  // ─────────────────────────── mobile ───────────────────────────

  void _paintStacked(
    Canvas canvas,
    PathMetric metric,
    _StackedLayout layout,
    double progress,
  ) {
    final tangent = metric.getTangentForOffset(metric.length / 2);
    if (tangent == null) return;

    final left = tangent.position.dx + _stackClearance;
    var top = tangent.position.dy - layout.height / 2;

    for (var i = 0; i < layout.words.length; i++) {
      final word = layout.words[i];
      final raw = ((progress - (_stackStart + i * _stackStep)) / _stackSpan)
          .clamp(0.0, 1.0)
          .toDouble();
      final t = Curves.easeOutCubic.transform(raw);

      if (t > 0) {
        final offset = Offset(
          left + (layout.width - word.width) / 2 - 10 * (1 - t),
          top + 6 * (1 - t),
        );
        final fading = t < 1;
        if (fading) {
          canvas.saveLayer(
            (offset & Size(word.width, word.height)).inflate(6),
            Paint()..color = Colors.white.withValues(alpha: t),
          );
        }
        word.outline.paint(canvas, offset);
        word.fill.paint(canvas, offset);
        if (fading) canvas.restore();
      }
      top += word.height + _stackGap;
    }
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
        final color = w == redWord && redIndices.contains(i)
            ? EnglandRouteText._red
            : accentWords.contains(w)
                ? palette.accent
                : palette.ink;
        built.add(
          _Glyph(
            _painter(shaped, style(color)),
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
    width = built.fold<double>(0, (sum, g) => sum + g.width) + gap * gaps;

    // Reading order runs right→left, so start at the right edge.
    var right = width;
    for (final glyph in built) {
      if (glyph.startsWord) right -= gap;
      glyph.center = right - glyph.width / 2;
      right -= glyph.width;
    }

    glyphs = List<_Glyph>.unmodifiable(built);
    baseline = built.first.fill
        .computeDistanceToActualBaseline(TextBaseline.alphabetic);
  }

  late final List<_Glyph> glyphs;
  late final double width;
  late final double baseline;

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
  const _Segment(this.text, {this.accent = false});

  final String text;
  final bool accent;
}

class _StackedWord {
  const _StackedWord(this.fill, this.outline);

  final TextPainter fill;
  final TextPainter outline;

  double get width => fill.width;
  double get height => fill.height;
}

class _StackedLayout {
  _StackedLayout({
    required List<List<_Segment>> lines,
    required double fontSize,
    required double gap,
    required _Palette palette,
  }) {
    final stroke = _strokePaint(palette.outline);
    final built = <_StackedWord>[];

    for (final line in lines) {
      final fill = TextPainter(
        text: TextSpan(
          style: TextStyle(
            fontFamily: 'Ruqaa',
            fontSize: fontSize,
            color: palette.ink,
          ),
          children: [
            for (final segment in line)
              TextSpan(
                text: segment.text,
                style: TextStyle(
                  color: segment.accent ? palette.accent : palette.ink,
                ),
              ),
          ],
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout();

      final outline = _painter(
        line.map((segment) => segment.text).join(),
        TextStyle(
          fontFamily: 'Ruqaa',
          fontSize: fontSize,
          foreground: stroke,
        ),
      );

      built.add(_StackedWord(fill, outline));
    }

    words = List<_StackedWord>.unmodifiable(built);
    width = built.fold<double>(0, (m, w) => math.max(m, w.width));
    height = built.fold<double>(0, (sum, w) => sum + w.height) +
        gap * (built.length - 1);
  }

  late final List<_StackedWord> words;
  late final double width;
  late final double height;
}
