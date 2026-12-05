// Root widget: provides the cubits and sets the RTL Arabic theme.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/pages/site_page.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';

class MarbleApp extends StatelessWidget {
  const MarbleApp({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<ShellCubit>()),
          BlocProvider(create: (_) => serviceLocator<ContentCubit>()),
          BlocProvider(create: (_) => serviceLocator<WorksCubit>()),
          BlocProvider(create: (_) => serviceLocator<ContactCubit>()),
        ],
        child: MaterialApp(
          title: 'أسامة غريب | مقاول رخام',
          debugShowCheckedModeBanner: false,
          locale: const Locale('ar', 'EG'),
          supportedLocales: const [Locale('ar', 'EG')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor: AppColors.ivory,
            splashFactory: NoSplash.splashFactory,
            highlightColor: Colors.transparent,
          ),
          home: const SitePage(),
        ),
      );
}
