import 'dart:ui' show ImageFilter;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';

@immutable
class MarbleTextContent {
  const MarbleTextContent({
    required this.lead,
    required this.body,
    required this.closing,
    this.highlight,
  });

  final String lead;
  final String body;
  final String closing;
  final String? highlight;
}

enum MarbleCardKind { about, england }

@immutable
class MarbleTextStyle {
  const MarbleTextStyle({
    required this.asset,
    required this.panel,
    required this.leadInk,
    required this.bodyInk,
    required this.accent,
    required this.shadows,
  });

  final String asset;
  final Color panel;
  final Color leadInk;
  final Color bodyInk;
  final Color accent;
  final List<Shadow> shadows;

  factory MarbleTextStyle.forCard(
    BuildContext context,
    MarbleCardKind kind,
  ) {
    final dark = context.palette.isDark;
    if (kind == MarbleCardKind.about && dark) {
      return MarbleTextStyle(
        asset: 'assets/images/webp/galaxy.webp',
        panel: const Color.fromRGBO(10, 12, 12, .66),
        leadInk: const Color(0xFFF3EFE6),
        bodyInk: const Color(0xFFE4E0D6),
        accent: const Color(0xFFD9B878),
        shadows: const [
          Shadow(offset: Offset(0, 1), blurRadius: 3, color: Color(0xCC000000)),
        ],
      );
    }
    if (kind == MarbleCardKind.england && dark) {
      return MarbleTextStyle(
        asset: 'assets/images/webp/honey_onyx.webp',
        panel: const Color.fromRGBO(255, 248, 236, .72),
        leadInk: const Color(0xFF2B1D0D),
        bodyInk: const Color(0xFF3A2A16),
        accent: const Color(0xFF8A5A1C),
        shadows: const [
          Shadow(offset: Offset(0, 1), color: Color(0xB3FFFFFF)),
        ],
      );
    }
    final isAbout = kind == MarbleCardKind.about;
    return MarbleTextStyle(
      asset: isAbout
          ? 'assets/images/webp/glala.webp'
          : 'assets/images/webp/calacatta.webp',
      // Keep the same warm translucent glass treatment on both light cards.
      // The lower opacity lets the Calacatta pattern remain visible.
      panel: const Color.fromRGBO(255, 250, 241, .48),
      leadInk: const Color(0xFF1D2622),
      bodyInk: const Color(0xFF2A342F),
      accent: const Color(0xFF7A5C2C),
      shadows: const [
        Shadow(offset: Offset(0, 1), color: Color(0xCCFFFFFF)),
        Shadow(blurRadius: 8, color: Color(0xB3FFFFFF)),
      ],
    );
  }
}

class MarbleTextCard extends StatelessWidget {
  const MarbleTextCard({
    super.key,
    required this.kind,
    required this.content,
    this.anchorKey,
    this.overlay,
  });

  final MarbleCardKind kind;
  final MarbleTextContent content;
  final GlobalKey? anchorKey;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final style = MarbleTextStyle.forCard(context, kind);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: mobile ? 270 : 340),
        child: SizedBox(
          height: mobile ? 440 : 480,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _material(style, mobile)),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: context.palette.brass.withValues(alpha: .7),
                      ),
                    ),
                  ),
                ),
              ),
              if (anchorKey != null)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(key: anchorKey, width: 1, height: 1),
                  ),
                ),
              if (overlay != null)
                Positioned(
                  top: -78,
                  left: 0,
                  right: 0,
                  child: Center(child: overlay),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _material(MarbleTextStyle style, bool mobile) => Material(
        elevation: 14,
        shadowColor: Colors.black.withValues(alpha: .24),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(style.asset, fit: BoxFit.cover),
            Padding(
              padding: const EdgeInsets.all(22),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: _glassPanel(style, mobile),
              ),
            ),
          ],
        ),
      );

  Widget _glassPanel(MarbleTextStyle style, bool mobile) {
    final panel = Container(
      padding: EdgeInsets.symmetric(
        horizontal: mobile ? 12 : 18,
        vertical: mobile ? 16 : 20,
      ),
      decoration: BoxDecoration(
        color: style.panel,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            offset: Offset(0, 4),
            blurRadius: 18,
            color: Color(0x26000000),
          ),
        ],
      ),
      child: Center(
        // Both cards use the same fixed type scale. Their content wraps
        // naturally instead of allowing FittedBox to shrink one card.
        child: SizedBox(
          width: mobile ? 202 : 260,
          child: _textContent(style, mobile),
        ),
      ),
    );

    // BackdropFilter is expensive/unsupported in some Flutter Web render
    // paths. Keep the translucent glass color on web without applying blur.
    if (kIsWeb) return panel;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 7, sigmaY: 7),
      child: panel,
    );
  }

  Widget _textContent(MarbleTextStyle style, bool mobile) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            content.lead,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppText.hand(mobile ? 16 : 18, color: style.leadInk).copyWith(
              height: 2.2,
              shadows: style.shadows,
            ),
          ),
          _separator(style.accent),
          _bodyText(style, mobile),
          _separator(style.accent),
          Text(
            content.closing,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: AppText.display(
              mobile ? 14 : 15.5,
              color: style.accent,
            ).copyWith(height: 1.9, shadows: style.shadows),
          ),
        ],
      );

  Widget _bodyText(MarbleTextStyle style, bool mobile) {
    final bodyStyle = AppText.body(
      mobile ? 12.5 : 13.5,
      color: style.bodyInk,
      weight: FontWeight.w500,
    ).copyWith(height: 1.95, shadows: style.shadows);

    final keyword = content.highlight;
    if (keyword == null) {
      return Text(
        content.body,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: bodyStyle,
      );
    }

    final start = content.body.indexOf(keyword);
    if (start < 0) {
      return Text(
        content.body,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.right,
        style: bodyStyle,
      );
    }

    final end = start + keyword.length;
    return Text.rich(
      TextSpan(
        style: bodyStyle,
        children: [
          TextSpan(text: content.body.substring(0, start)),
          TextSpan(
            text: keyword,
            style: TextStyle(color: style.accent, fontWeight: FontWeight.w500),
          ),
          TextSpan(text: content.body.substring(end)),
        ],
      ),
      textDirection: TextDirection.rtl,
      textAlign: TextAlign.right,
    );
  }

  Widget _separator(Color accent) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: 0),
                      accent.withValues(alpha: .8),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Transform.rotate(
              angle: .785398,
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),
            const SizedBox(width: 7),
            Expanded(
              child: Container(
                height: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      accent.withValues(alpha: .8),
                      accent.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
