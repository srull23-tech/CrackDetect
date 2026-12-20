import 'package:flutter/material.dart';

import 'ui/splash_page.dart';
import 'widget/tema.dart';

void main() {
  runApp(const CrackDetectApp());
}

class CrackDetectApp extends StatelessWidget {
  const CrackDetectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CrackDetect',
      debugShowCheckedModeBanner: false,
      theme: temaAplikasi(),
      home: const SplashPage(),
    );
  }
}
