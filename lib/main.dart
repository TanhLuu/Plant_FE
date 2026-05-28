import 'package:flutter/material.dart';
import 'injection_container.dart';
import 'app/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize dependencies
  await initDependencies();

  runApp(const PlantCareApp());
}
