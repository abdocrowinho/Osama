// The works as a scattered album: each photo sits on a paper card, tilted a
// little and overlapping its neighbour, and it drifts into place as it comes
// into view.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:visibility_detector/visibility_detector.dart';

class WorkCollage extends StatelessWidget {
  const WorkCollage({super.key, required this.items});

  final List<WorkItem> items;

  static const _angles = [-2.6, 1.8, -1.2, 2.9, -2.1, 1.4];

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Column(
      children: [
        for (var i = 0; i < items.length; i++)
          _ScatteredCard(
            item: items[i],
            angle: _angles[i % _angles.length],
            widthFactor: mobile
                ? (i.isEven ? 0.92 : 0.86)
                : (i.isEven ? 0.62 : 0.54),
            alignEnd: i.isOdd,
            lift: i == 0
                ? 0
                : mobile
                    ? (i.isEven ? 22 : 34)
                    : (i.isEven ? 44 : 66),
          ),
      ],
    );
  }
}

class _ScatteredCard extends StatefulWidget {
  const _ScatteredCard({
    required this.item,
    required this.angle,
    required this.widthFactor,
    required this.alignEnd,
    required this.lift,
  });

  final WorkItem item;
  final double angle;
  final double widthFactor;
  final bool alignEnd;
  final double lift;

  @override
  State<_ScatteredCard> createState() => _ScatteredCardState();
}

class _ScatteredCardState extends State<_ScatteredCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 950));
  late final Animation<double> _t =
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic);
  final Key _detectorKey = UniqueKey();
  bool _hovered = false;
  bool _started = false;

  void _onVisibility(VisibilityInfo info) {
    if (_started || info.visibleFraction < 0.15) return;
    _started = true;
    if (Layout.reduceMotion(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = Layout.reduceMotion(context);
    return Align(
      alignment: widget.alignEnd
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: FractionallySizedBox(
        widthFactor: widget.widthFactor,
        child: VisibilityDetector(
          key: _detectorKey,
          onVisibilityChanged: _onVisibility,
          child: AnimatedBuilder(
            animation: _t,
            builder: (context, child) {
              final t = _t.value;
              return Transform.translate(
                offset: Offset(0, widget.lift + (1 - t) * 70),
                child: Opacity(
                  opacity: reduce ? 1 : t,
                  child: Transform.rotate(
                    angle: (widget.angle * 2.4 * (1 - t) + widget.angle * t) * 3.14159 / 180,
                    child: child,
                  ),
                ),
              );
            },
            child: AnimatedRotation(
              turns: (_hovered && !reduce ? 1.6 : 0) / 360,
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              child: AnimatedScale(
                scale: _hovered && !reduce ? 1.02 : 1,
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                child: _Card(
                  item: widget.item,
                  onHover: (value) => setState(() => _hovered = value),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.item, required this.onHover});

  final WorkItem item;
  final ValueChanged<bool> onHover;

  @override
  Widget build(BuildContext context) => MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onHover(true),
        onExit: (_) => onHover(false),
        child: GestureDetector(
          onTap: () =>
              context.read<WorksCubit>().onIntent(WorkOpened(item.number)),
          child: Container(
            decoration: BoxDecoration(
              color: context.palette.surface,
              boxShadow: [
                BoxShadow(
                  color: Color(0x24000000),
                  blurRadius: 30,
                  offset: Offset(0, 16),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: item.aspectRatio,
                  child: Image.asset(
                    Assets.work(item.number),
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _Perforation(),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Text(arabicNumber(item.number),
                              style: AppText.label(color: context.palette.brass)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              item.title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.body(14, color: context.palette.muted),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

/// The dotted tear line of a ticket stub.
class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          const dash = 4.0;
          const gap = 4.0;
          final count = (constraints.maxWidth / (dash + gap)).floor();
          return Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                if (i > 0) const SizedBox(width: gap),
                Container(
                  width: dash,
                  height: 1,
                  color: context.palette.hairline,
                ),
              ],
            ],
          );
        },
      );
}
