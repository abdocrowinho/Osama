// A works photo addressed by the number recorded in the works table, drawn from
// the `works-list` endpoint. The bundle carries no works photos at all, so a
// photo that has not arrived yet shows the paper tone the cards use.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';

class WorkPhoto extends StatelessWidget {
  const WorkPhoto({
    super.key,
    required this.number,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.cacheWidth = 640,
  });

  /// The photo's number in the works table, the same number the grid uses.
  final int number;

  final BoxFit fit;
  final double? width;
  final double? height;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final url = context.select<WorksCubit, String?>((cubit) {
      for (final work in cubit.state.works) {
        if (work.number == number) return work.imageUrl;
      }
      return null;
    });
    return SizedBox(
      width: width,
      height: height,
      child: url == null || url.isEmpty
          ? _paper
          : Image.network(
              url,
              fit: fit,
              cacheWidth: cacheWidth,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => _paper,
              frameBuilder: _fade,
            ),
    );
  }

  static const _paper = DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE9E4DA), Color(0xFFF3EFE7)],
      ),
    ),
    child: SizedBox.expand(),
  );

  Widget _fade(BuildContext context, Widget child, int? frame, bool sync) {
    final ready = sync || frame != null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (!ready) _paper,
        AnimatedOpacity(
          opacity: ready ? 1 : 0,
          duration: const Duration(milliseconds: 220),
          child: child,
        ),
      ],
    );
  }
}
