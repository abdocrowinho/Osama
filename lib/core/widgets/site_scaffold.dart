import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/mvi/event_listener.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/event/shell_event.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/shell/presentation/widgets/mobile_menu.dart';
import 'package:osama_marble/features/shell/presentation/widgets/nav_bar.dart';

class SiteScaffold extends StatefulWidget {
  const SiteScaffold({
    super.key,
    required this.section,
    required this.slivers,
    this.overlay = const SizedBox.shrink(),
  });

  final SiteSection section;
  final List<Widget> slivers;
  final Widget overlay;

  @override
  State<SiteScaffold> createState() => _SiteScaffoldState();
}

class _SiteScaffoldState extends State<SiteScaffold> {
  late final ShellCubit _cubit;
  bool _isNavigatingAway = false;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ShellCubit>();
    _cubit.onIntent(StandaloneSectionChanged(widget.section));
  }

  @override
  void dispose() {
    if (_cubit.state.standaloneSection == widget.section) {
      _cubit.onIntent(const StandaloneSectionChanged(null));
    }
    super.dispose();
  }

  void _onEvent(ShellEvent event) {
    if (event case ScrollToSection(:final section)) {
      if (_isNavigatingAway || section == widget.section) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent) return;

      _isNavigatingAway = true;
      Navigator.of(context).pop();

      // Wait until this route has fully left the navigator before asking the
      // home page to scroll. A post-frame callback can run during the pop
      // animation, while this listener is still mounted and can pop twice.
      route.completed.then((_) {
        _cubit.onIntent(const StandaloneSectionChanged(null));
        _cubit.onIntent(SectionRequested(section));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final horizontalPadding = width > Layout.maxContentWidth
        ? (width - Layout.maxContentWidth) / 2
        : Layout.horizontalPadding(context);
    return EventListener<ShellEvent>(
      cubit: _cubit,
      onEvent: _onEvent,
      child: Scaffold(
        backgroundColor: context.palette.background,
        body: Column(
          children: [
            const NavBar(),
            Expanded(
              child: Stack(
                children: [
                  CustomScrollView(
                    slivers: [
                      for (final sliver in widget.slivers)
                        SliverPadding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPadding,
                            vertical: 12,
                          ),
                          sliver: sliver,
                        ),
                    ],
                  ),
                  BlocBuilder<ShellCubit, ShellState>(
                    buildWhen: (a, b) => a.isMenuOpen != b.isMenuOpen,
                    builder: (context, state) => state.isMenuOpen
                        ? const Positioned.fill(
                            child: MobileMenu(topPadding: 24),
                          )
                        : const SizedBox.shrink(),
                  ),
                  Positioned.fill(child: widget.overlay),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
