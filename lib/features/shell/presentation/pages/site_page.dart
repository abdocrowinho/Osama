// The single page: all sections in order, fixed navigation on top, lightbox
// and phone menu above. Owns the scroll controller and the section keys.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/mvi/event_listener.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/core/widgets/marble_background.dart';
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
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_cubit.dart';
import 'package:osama_marble/features/marble_catalog/presentation/widgets/marble_catalog_section.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  bool _introReady = false;
  static const _introSeenKey = 'osama_intro_seen_v1';
  final ValueNotifier<double> _offset = ValueNotifier(0);
  final Map<SiteSection, GlobalKey> _keys = {
    for (final s in SiteSection.values) s: GlobalKey(),
  };

  @override
  void initState() {
    super.initState();
    unawaited(_restoreIntroState());
    _scroll.addListener(() {
      _offset.value = _scroll.offset;
      context.read<ShellCubit>().onIntent(ScrollOffsetChanged(_scroll.offset));
      _updateActiveSection();
    });
  }

  Future<void> _restoreIntroState() async {
    var seen = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool(_introSeenKey) ?? false;
    } catch (_) {
      // If storage is unavailable, keep the first-visit intro experience.
    }
    if (!mounted) return;
    if (seen) HomeRequestSequence.introFinished();
    setState(() {
      _introReleased = seen;
      _introReady = true;
    });
  }

  Future<void> _persistIntroSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_introSeenKey, true);
    } catch (_) {
      // The intro still stays dismissed for the current page session.
    }
  }

  void _skipIntro() {
    _introKey.currentState?.releaseForNavigation(() {});
  }

  @override
  void dispose() {
    _offset.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _updateActiveSection() {
    if (context.read<ShellCubit>().state.standaloneSection != null) return;
    var active = SiteSection.home;
    var closestTop = double.negativeInfinity;
    for (final section in SiteSection.navigation) {
      final render = _keys[section]?.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) continue;
      final top = render.localToGlobal(Offset.zero).dy;
      if (top <= 72 && top > closestTop) {
        closestTop = top;
        active = section;
      }
    }
    context.read<ShellCubit>().onIntent(ActiveSectionChanged(active));
  }

  void _onShellEvent(ShellEvent event) {
    if (context.read<ShellCubit>().state.standaloneSection != null) return;
    switch (event) {
      case ScrollToSection(:final section):
        if (section == SiteSection.home) {
          if (_introReleased && _scroll.hasClients) _scroll.jumpTo(0);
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
    if (released) {
      HomeRequestSequence.introFinished();
      unawaited(_persistIntroSeen());
    }
    if (mounted) setState(() => _introReleased = released);
    if (released && _scroll.hasClients && _scroll.offset != 0) _scroll.jumpTo(0);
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

  Widget _section(SiteSection section, Widget child) => KeyedSubtree(
        key: _keys[section],
        child: MarbleBackground(
          alternate: switch (section) {
            SiteSection.about || SiteSection.works || SiteSection.process ||
            SiteSection.marbleCatalog => true,
            _ => false,
          },
          child: child,
        ),
      );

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
            child: Stack(children: [
              _buildScroll(),
              if (!_introReady)
                Positioned.fill(
                  child: ColoredBox(color: context.palette.background),
                ),
              if (_introReady && !_introReleased)
                Positioned.fill(
                  child: IntroSection(
                    key: _introKey,
                    onReleased: _onIntroReleased,
                  ),
                ),
              if (_introReady)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: _TopLayer(
                    introVisible: !_introReleased,
                    onSkipIntro: _skipIntro,
                  ),
                ),
              const Positioned.fill(child: Lightbox()),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildScroll() => SingleChildScrollView(
        controller: _scroll,
        physics: _introReady && _introReleased ? null : const NeverScrollableScrollPhysics(),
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
          _section(SiteSection.marbleCatalog, BlocProvider(create: (_) => serviceLocator<MarbleCatalogCubit>()..load(), child: const MarbleCatalogSection())),
          _section(SiteSection.contact, const ContactSection()),
          MarbleBackground(alternate: true, child: const SiteFooter()),
        ]),
      ); 
}

class _TopLayer extends StatelessWidget {
  const _TopLayer({required this.introVisible, required this.onSkipIntro});
  final bool introVisible;
  final VoidCallback onSkipIntro;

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
            NavBar(onIntro: introVisible, onSkipIntro: onSkipIntro),
          ]),
        ));
      });
}
