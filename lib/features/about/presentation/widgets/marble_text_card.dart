import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';

class MarbleTextCard extends StatelessWidget {
  const MarbleTextCard({
    super.key,
    required this.asset,
    required this.paragraph,
    this.anchorKey,
    this.overlay,
  });

  final String asset;
  final String paragraph;
  final GlobalKey? anchorKey;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: mobile ? 270 : 340),
        child: SizedBox(
          height: mobile ? 390 : 460,
          width: double.infinity,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: _material(context, mobile)),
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
                  top: -66,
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

  Widget _material(BuildContext context, bool mobile) => Material(
        elevation: 14,
        shadowColor: Colors.black.withValues(alpha: .24),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(asset, fit: BoxFit.cover),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: mobile ? 19 : 30,
                vertical: mobile ? 23 : 34,
              ),
              child: Center(
                child: Text(
                  paragraph,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  style: AppText.body(
                    mobile ? 13 : 15,
                    color: Colors.black,
                    weight: FontWeight.bold,
                  ).copyWith(
                    height: mobile ? 1.65 : 1.8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}
