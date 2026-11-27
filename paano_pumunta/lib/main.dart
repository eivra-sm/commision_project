import 'package:flutter/material.dart';
import 'auth_screens.dart';
import 'common.dart';

void main() => runApp(const PaanoPumuntaApp());

class PaanoPumuntaApp extends StatelessWidget {
  const PaanoPumuntaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paano Pumunta?',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: C.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: C.pink,
          brightness: Brightness.dark,
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
