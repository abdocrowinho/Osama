import 'package:flutter/material.dart';

class EnglandFlag extends StatelessWidget {
  const EnglandFlag({super.key});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/england-flag.png',
        width: 56,
        height: 78,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
      );
}
