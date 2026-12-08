import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';

/// Paints the England route caption while preserving Arabic shaping.
///
/// Desktop glyph geometry and the mobile stacked rows are cached. Animation
/// frames reuse the cached paragraphs rather than laying out text repeatedly.
class EnglandRouteText {
  EnglandRouteText({List<int> redIndices = const [1, 2, 3]})
      : redIndices = List<int>.unmodifiable(redIndices);

  static const String _sourceText =
      'من السيدة عائشة لمدينة مانشستر في إنجلترا';
  static const Color _ink = Color(0xFFDFE6E1);
  static const Color _outline = Color(0xFF1C2420);
  static const Color _red = Color(0xFFE5253A);

  final List<int> redIndices;

  _RouteTextLayout? _desktop;
  _MobileRouteTextLayout? _mobile;

  void paint(
    Canvas canvas,
    PathMetric metric, {
    required double progress,
    required bool mobile,
    required Color accent,
  }) {
    final value = progress.clamp(0.0, 1.0).toDouble();
    if (value < .45 || metric.length <= 0) return;

    final opacity = ((value - .45) / (.8 - .45)).clamp(0.0, 1.0).toDouble();

    canvas.saveLayer(
      null,
      Paint()..color = Colors.white.withValues(alpha: opacity),
    );

    if (mobile) {
      _paintStacked(canvas, metric, _mobileLayout(accent), offset: 12);
    } else {
      _paintCurved(canvas, metric, _desktopLayout(accent), offset: 16);
    }

    canvas.restore();
  }

  _RouteTextLayout _desktopLayout(Color accent) {
    final cached = _desktop;
    if (cached != null && cached.accent == accent) return cached;

    final result = _RouteTextLayout(
      text: _sourceText.replaceAll(' ', '\u2004'),
      fontSize: 22,
      accent: accent,
      redIndices: redIndices,
    );
    _desktop = result;
    return result;
  }

  _MobileRouteTextLayout _mobileLayout(Color accent) {
    final cached = _mobile;
    if (cached != null && cached.accent == accent) return cached;

    final result = _MobileRouteTextLayout(
      accent: accent,
      redIndices: redIndices,
    );
    _mobile = result;
    return result;
  }

  void _paintStacked(
    Canvas canvas,
    PathMetric metric,
    _MobileRouteTextLayout layout, {
    required double offset,
  }) {
    final tangent = metric.getTangentForOffset(metric.length / 2);
    if (tangent == null) return;

    final center = tangent.position + Offset(0, -offset);
    var y = center.dy - layout.totalHeight / 2;

    for (final row in layout.rows) {
      final x = center.dx - row.fill.width / 2;
      row.outline.paint(canvas, Offset(x, y));
      row.fill.paint(canvas, Offset(x, y));
      y += row.height + _MobileRouteTextLayout.rowSpacing;
    }
  }

  void _paintCurved(
    Canvas canvas,
    PathMetric metric,
    _RouteTextLayout layout, {
    required double offset,
  }) {
    final startDistance = (metric.length - layout.fill.width) / 2;

    for (final rect in layout.glyphRects) {
      final distance = startDistance + rect.center.dx;
      if (distance < 0 || distance > metric.length) continue;

      final tangent = metric.getTangentForOffset(distance);
      if (tangent == null) continue;

      final normal = Offset(
        math.sin(tangent.angle),
        -math.cos(tangent.angle),
      );
      final position = tangent.position + normal * offset;

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(tangent.angle);
      canvas.translate(-rect.center.dx, -layout.baseline);
      final localGlyphRect = rect.shift(
        Offset(-rect.center.dx, -layout.baseline),
      );
      canvas.clipRect(localGlyphRect);
      layout.outline.paint(canvas, Offset.zero);
      layout.fill.paint(canvas, Offset.zero);
      canvas.restore();
    }
  }
}

class _RouteTextLayout {
  _RouteTextLayout({
    required String text,
    required double fontSize,
    required this.accent,
    required List<int> redIndices,
  }) {
    final baseStyle = TextStyle(
      fontFamily: 'Ruqaa',
      fontSize: fontSize,
      color: EnglandRouteText._ink,
    );
    final fillSpan = _buildFillSpan(text, baseStyle, accent, redIndices);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = EnglandRouteText._outline;

    fill = TextPainter(
      text: fillSpan,
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      maxLines: 1,
    )..layout();

    outline = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: 'Ruqaa',
          fontSize: fontSize,
          foreground: strokePaint,
        ),
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.center,
      maxLines: 1,
    )..layout();

    final metrics = fill.computeLineMetrics();
    baseline = metrics.isEmpty ? fill.height : metrics.first.baseline;
    glyphRects = _collectGlyphRects(text, fill);
  }

  final Color accent;
  late final TextPainter fill;
  late final TextPainter outline;
  late final double baseline;
  late final List<Rect> glyphRects;

  static TextSpan _buildFillSpan(
    String text,
    TextStyle baseStyle,
    Color accent,
    List<int> redIndices,
  ) {
    final ranges = <_TextColorRange>[];

    const firstAccent = 'من السيدة عائشة';
    const secondAccent = 'مانشستر';
    final firstStart = text.indexOf(firstAccent.replaceAll(' ', '\u2004'));
    final secondStart = text.indexOf(secondAccent);

    if (firstStart >= 0) {
      ranges.add(
        _TextColorRange(
          firstStart,
          firstStart + firstAccent.length,
          accent,
        ),
      );
    }
    if (secondStart >= 0) {
      ranges.add(
        _TextColorRange(
          secondStart,
          secondStart + secondAccent.length,
          accent,
        ),
      );
    }

    const finalWord = 'إنجلترا';
    final finalStart = text.indexOf(finalWord);
    if (finalStart >= 0) {
      for (final index in redIndices.toSet()) {
        if (index < 0 || index >= finalWord.length) continue;
        ranges.add(
          _TextColorRange(
            finalStart + index,
            finalStart + index + 1,
            EnglandRouteText._red,
          ),
        );
      }
    }

    ranges.sort((a, b) => a.start.compareTo(b.start));
    final spans = <TextSpan>[];
    var cursor = 0;

    for (final range in ranges) {
      if (range.start < cursor) continue;
      if (range.start > cursor) {
        spans.add(
          TextSpan(text: text.substring(cursor, range.start)),
        );
      }
      spans.add(
        TextSpan(
          text: text.substring(range.start, range.end),
          style: TextStyle(color: range.color),
        ),
      );
      cursor = range.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return TextSpan(style: baseStyle, children: spans);
  }

  static List<Rect> _collectGlyphRects(String text, TextPainter painter) {
    final rects = <Rect>[];

    for (var i = 0; i < text.length; i++) {
      if (text[i].trim().isEmpty) continue;

      final boxes = painter.getBoxesForSelection(
        TextSelection(baseOffset: i, extentOffset: i + 1),
      );

      for (final box in boxes) {
        final rect = box.toRect();
        var merged = false;

        // Arabic ligatures and combining marks can return the same or
        // overlapping selection box for more than one UTF-16 code unit.
        for (var j = 0; j < rects.length; j++) {
          if (rects[j].inflate(.25).overlaps(rect.inflate(.25))) {
            rects[j] = rects[j].expandToInclude(rect);
            merged = true;
            break;
          }
        }

        if (!merged) rects.add(rect);
      }
    }

    return rects;
  }
}

class _MobileRouteTextLayout {
  _MobileRouteTextLayout({
    required this.accent,
    required List<int> redIndices,
  }) {
    const fontSize = 16.0;
    final baseStyle = TextStyle(
      fontFamily: 'Ruqaa',
      fontSize: fontSize,
      color: EnglandRouteText._ink,
    );

    final lineSpans = <TextSpan>[
      _singleColorLine('من', accent, baseStyle),
      _singleColorLine('السيدة', accent, baseStyle),
      _singleColorLine('عائشة', accent, baseStyle),
      TextSpan(
        style: baseStyle,
        children: [
          const TextSpan(text: 'لمدينة '),
          TextSpan(text: 'مانشستر', style: TextStyle(color: accent)),
        ],
      ),
      _finalLine(baseStyle, redIndices),
    ];

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeJoin = StrokeJoin.round
      ..color = EnglandRouteText._outline;

    rows = lineSpans.map((span) {
      final fill = TextPainter(
        text: span,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        maxLines: 1,
      )..layout();

      final plainText = span.toPlainText();
      final outline = TextPainter(
        text: TextSpan(
          text: plainText,
          style: TextStyle(
            fontFamily: 'Ruqaa',
            fontSize: fontSize,
            foreground: strokePaint,
          ),
        ),
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        maxLines: 1,
      )..layout();

      return _MobileRouteTextRow(
        fill: fill,
        outline: outline,
        height: math.max(fill.height, outline.height),
      );
    }).toList(growable: false);

    totalHeight = rows.fold<double>(
          0,
          (sum, row) => sum + row.height,
        ) +
        rowSpacing * (rows.length - 1);
  }

  final Color accent;
  static const double rowSpacing = 1.5;
  late final List<_MobileRouteTextRow> rows;
  late final double totalHeight;

  static TextSpan _singleColorLine(
    String text,
    Color color,
    TextStyle baseStyle,
  ) =>
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: text, style: TextStyle(color: color)),
        ],
      );

  static TextSpan _finalLine(
    TextStyle baseStyle,
    List<int> redIndices,
  ) {
    const word = 'إنجلترا';
    final red = redIndices.toSet()
      ..removeWhere((index) => index < 1 || index > 3);
    final spans = <TextSpan>[const TextSpan(text: 'في ')];

    var cursor = 0;
    for (final index in (red.toList()..sort())) {
      if (index > cursor) {
        spans.add(TextSpan(text: word.substring(cursor, index)));
      }
      spans.add(
        TextSpan(
          text: word.substring(index, index + 1),
          style: const TextStyle(color: EnglandRouteText._red),
        ),
      );
      cursor = index + 1;
    }
    if (cursor < word.length) {
      spans.add(TextSpan(text: word.substring(cursor)));
    }

    return TextSpan(style: baseStyle, children: spans);
  }
}

class _MobileRouteTextRow {
  const _MobileRouteTextRow({
    required this.fill,
    required this.outline,
    required this.height,
  });

  final TextPainter fill;
  final TextPainter outline;
  final double height;
}

class _TextColorRange {
  const _TextColorRange(this.start, this.end, this.color);

  final int start;
  final int end;
  final Color color;
}