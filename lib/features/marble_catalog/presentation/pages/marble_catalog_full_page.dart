import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/features/marble_catalog/data/repositories/marble_catalog_repository_impl.dart';
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_cubit.dart';
import 'package:osama_marble/features/marble_catalog/presentation/widgets/marble_catalog_section.dart';

class MarbleCatalogFullPage extends StatelessWidget {
  const MarbleCatalogFullPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('كتالوج الرخام بالكامل')),
        body: SingleChildScrollView(
          child: BlocProvider(
            create: (_) => MarbleCatalogCubit(
              MarbleCatalogRepositoryImpl(),
              loadAll: true,
            )..load(),
            child: const MarbleCatalogSection(fullPage: true),
          ),
        ),
      );
}
