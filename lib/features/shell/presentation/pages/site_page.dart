// The single page: all sections in order, fixed navigation on top, lightbox
// and phone menu above. Owns the scroll controller and the section keys.
import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/mvi/event_listener.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/about/presentation/widgets/about_section.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/event/contact_event.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_section.dart';
import 'package:osama_marble/features/content/presentation/widgets/pricing_section.dart';
import 'package:osama_marble/features/content/presentation/widgets/process_section.dart';
import 'package:osama_marble/features/content/presentation/widgets/services_section.dart';
import 'package:osama_marble/features/hero/presentation/widgets/hero_section.dart';
import 'package:osama_marble/features/intro/intro_section.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/event/shell_event.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/shell/presentation/widgets/mobile_menu.dart';
import 'package:osama_marble/features/shell/presentation/widgets/nav_bar.dart';
import 'package:osama_marble/features/shell/presentation/widgets/site_footer.dart';
import 'package:osama_marble/features/works/presentation/widgets/lightbox.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/behind_scenes_section.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_section.dart';
import 'package:osama_marble/features/marble_catalog/data/repositories/marble_catalog_repository_impl.dart';
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_cubit.dart';
import 'package:osama_marble/features/marble_catalog/presentation/widgets/marble_catalog_section.dart';
import 'package:url_launcher/url_launcher.dart';

class SitePage extends StatefulWidget {
  const SitePage({super.key});

  @override
  State<SitePage> createState() => _SitePageState();
}

class _SitePageState extends State<SitePage> {
  final ScrollController _scroll = ScrollController();
  final GlobalKey<IntroSectionState> _introKey = GlobalKey<IntroSectionState>();
  bool _introReleased = false;
  double? _touchStartY;
  final ValueNotifier<double> _offset = ValueNotifier(0);
  final Map<SiteSection, GlobalKey> _keys = {
    for (final s in SiteSection.values) s: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      _offset.value = _scroll.offset;
      context.read<ShellCubit>().onIntent(ScrollOffsetChanged(_scroll.offset));
    });
  }

  @override
  void dispose() {
    _offset.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _onShellEvent(ShellEvent event) {
    switch (event) {
      case ScrollToSection(:final section):
        if (section == SiteSection.home) {
          _introKey.currentState?.reenterHome();
          if (_introReleased) _scroll.jumpTo(0);
          return;
        }
        if (!_introReleased) {
          _introKey.currentState?.releaseForNavigation(() => _scrollToSection(section));
        } else {
          _scrollToSection(section);
        }
    }
  }

  void _scrollToSection(SiteSection section) {
    final target = _keys[section]?.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target, duration: Layout.reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 1100), curve: Curves.easeInOutCubic);
  }

  void _onIntroReleased(bool released) {
    if (released) HomeRequestSequence.introFinished();
    if (mounted) setState(() => _introReleased = released);
    if (released && _scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
  }

  void _onPointerDown(PointerDownEvent event) {
    if (event.kind == PointerDeviceKind.touch) _touchStartY = event.position.dy;
  }

  void _onPointerUp(PointerUpEvent event) {
    final start = _touchStartY;
    _touchStartY = null;
    if (event.kind == PointerDeviceKind.touch && start != null && _introReleased && _scroll.offset <= 2 && event.position.dy - start > 45) {
      _introKey.currentState?.reenterLast();
    }
  }

  void _onPointerPanZoom(PointerPanZoomUpdateEvent event) {
    if (_introReleased && _scroll.offset <= 2 && event.panDelta.dy < 0) _introKey.currentState?.reenterLast();
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (!_introReleased || _scroll.offset > 2) return;
    if (event is PointerScrollEvent && event.scrollDelta.dy < 0) _introKey.currentState?.reenterLast();
  }

  Future<void> _onContactEvent(ContactEvent event) async {
    switch (event) {
      case OpenUri(:final uri):
        await launchUrl(uri, webOnlyWindowName: '_blank');
      case ShowNotice(:final text):
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(text)));
    }
  }

  Widget _section(SiteSection section, Widget child) =>
      KeyedSubtree(key: _keys[section], child: child);

  @override
  Widget build(BuildContext context) {
    return EventListener<ShellEvent>(
      cubit: context.read<ShellCubit>(),
      onEvent: _onShellEvent,
      child: EventListener<ContactEvent>(
        cubit: context.read<ContactCubit>(),
        onEvent: _onContactEvent,
        child: Scaffold(
          backgroundColor: context.palette.background,
          body: ScrollOffsetScope(
            offset: _offset,
            jumpTo: (target) {
              if (!_scroll.hasClients) return;
              _scroll.animateTo(
                target.clamp(0.0, _scroll.position.maxScrollExtent),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
              );
            },
            child: Listener(
            onPointerDown: _onPointerDown,
            onPointerUp: _onPointerUp,
            onPointerSignal: _onPointerSignal,
            onPointerPanZoomUpdate: _onPointerPanZoom,
            child: Stack(children: [
              _buildScroll(),
              Positioned.fill(child: IntroSection(key: _introKey, onReleased: _onIntroReleased)),
              Positioned(top: 0, left: 0, right: 0, child: _TopLayer(introVisible: !_introReleased)),
              const Positioned.fill(child: Lightbox()),
            ]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildScroll() => SingleChildScrollView(
        controller: _scroll,
        physics: _introReleased ? null : const NeverScrollableScrollPhysics(),
        child: Column(children: [
          _section(
            SiteSection.home,
            const Column(
              children: [HeroSection()],
            ),
          ),
          _section(SiteSection.about, const AboutSection()),
          _section(SiteSection.services, const ServicesSection()),
          _section(SiteSection.works, const WorksSection()),
          _section(SiteSection.behindScenes, const BehindScenesSection()),
          _section(SiteSection.process, const ProcessSection()),
          _section(SiteSection.pricing, const PricingSection()),
          _section(SiteSection.marbleCatalog, BlocProvider(create: (_) => MarbleCatalogCubit(MarbleCatalogRepositoryImpl())..load(), child: const MarbleCatalogSection())),
          _section(SiteSection.contact, const ContactSection()),
          const SiteFooter(),
        ]),
      ); 
}

class _TopLayer extends StatelessWidget {
  const _TopLayer({required this.introVisible});
  final bool introVisible;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<ShellCubit, ShellState>(builder: (context, state) {
        final height = MediaQuery.sizeOf(context).height;
        return AnimatedOpacity(
          opacity: 1,
          duration: const Duration(milliseconds: 350),
          child: SizedBox(
          height: state.isMenuOpen ? height : 76,
          child: Stack(children: [
            if (state.isMenuOpen) const Positioned.fill(child: MobileMenu()),
            NavBar(onIntro: introVisible),
          ]),
        ));
      });
}
