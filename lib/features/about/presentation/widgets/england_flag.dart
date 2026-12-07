import 'dart:convert';

import 'package:flutter/material.dart';

class EnglandFlag extends StatelessWidget {
  const EnglandFlag({super.key});

  static const _png =
      'iVBORw0KGgoAAAANSUhEUgAAADgAAABOCAYAAAB1/dXCAAAA3klEQVR42u3bIQvCQBgG4JttxW6dJpsIdtvAP7Kf5B8RbHZBbCZdtVuMM6lDtG1zG88b78LxwAfHfXcXgnQ70efA/X4rql7klMx+zk3zY+WoOB6+XIO6cf9I2THoe4kCAgICAgICAgICtuK4dBiNi77A5tdLpEQBAQEBK90m6mo6Nd1VC+HdWVOigICAgICAgICArQCWr367nLKjUVCWJsVyMdns9udVCCGst3mkRAEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBAQEBv+X5wqK3ydKkyNKksT9SD5rZKOV0ZKsjAAAAAElFTkSuQmCC';

  @override
  Widget build(BuildContext context) => Image.memory(
        base64Decode(_png),
        width: 56,
        height: 78,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        filterQuality: FilterQuality.high,
      );
}
