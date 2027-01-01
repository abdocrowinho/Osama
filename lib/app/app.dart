// Root widget: provides the cubits, both themes and the RTL Arabic setup.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_theme.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/pages/site_page.dart';
import 'package:osama_marble/features/shell/presentation/state/shell_state.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';

class MarbleApp extends StatelessWidget {
  const MarbleApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) =>
                serviceLocator<ShellCubit>()..restoreTheme(),
          ),
          BlocProvider(create: (_) => serviceLocator<ContentCubit>()),
          BlocProvider(create: (_) => serviceLocator<WorksCubit>()),
          BlocProvider(create: (_) => serviceLocator<ContactCubit>()),
        ],
        child: BlocBuilder<ShellCubit, ShellState>(
          // Scroll and menu changes must not rebuild the whole app.
          buildWhen: (a, b) => a.isDarkTheme != b.isDarkTheme,
          builder: (context, state) => MaterialApp(
            title: 'أسامة غريب | مقاول رخام',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar', 'EG'),
            supportedLocales: const [Locale('ar', 'EG')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.isDarkTheme ? ThemeMode.dark : ThemeMode.light,
            builder: (context, child) => MediaQuery.withNoTextScaling(
              child: DefaultTextStyle.merge(
                style: GoogleFonts.alexandria(color: context.palette.textPrimary),
                child: _TypeScale(child: child ?? const SizedBox.shrink()),
              ),
            ),
            home: const SitePage(),
          ),
        ),
      );
}

/// Slightly smaller type on phones, so the page stays quiet on a small screen.
class _TypeScale extends StatelessWidget {
  const _TypeScale({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = width < 560 ? 0.88 : (width < 860 ? 0.93 : 1.0);
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: scale,
      minScaleFactor: scale,
      child: child,
    );
  }
}
