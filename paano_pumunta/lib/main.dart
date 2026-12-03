import 'package:flutter/material.dart';
import 'app_state.dart';
import 'auth_screens.dart';
import 'common.dart';

void main() => runApp(const PaanoPumuntaApp());

class PaanoPumuntaApp extends StatelessWidget {
  const PaanoPumuntaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        return MaterialApp(
          title: 'Paano Pumunta?',
          debugShowCheckedModeBanner: false,
          themeMode: AppState.instance.themeMode,
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF3F4F6),
            colorScheme: ColorScheme.fromSeed(
              seedColor: C.pink,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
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
      },
    );
  }
}