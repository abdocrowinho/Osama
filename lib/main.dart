// Starts the marble contractor website.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/app.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:visibility_detector/visibility_detector.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  VisibilityDetectorController.instance.updateInterval =
      const Duration(milliseconds: 80);
  configureDependencies();
  runApp(const MarbleApp());
}
