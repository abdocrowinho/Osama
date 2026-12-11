import 'package:flutter/material.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/behind_scenes_section.dart';

class BehindScenesFullPage extends StatelessWidget {
  const BehindScenesFullPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('كل فيديوهات خلف الكواليس')),
        body: const SingleChildScrollView(
          child: BehindScenesSection(fullPage: true),
        ),
      );
}
