import 'package:flutter/material.dart';

import 'home_screen.dart';

void main() => runApp(const ClassifierApp());

class ClassifierApp extends StatelessWidget {
  const ClassifierApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Photo Classifier',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}
