// =============================================================
// main.dart
// アプリの入口です。テーマ（色）を決めて、ゲーム画面を表示します。
// =============================================================

import 'package:flutter/material.dart';

import 'game/game_screen.dart';

void main() {
  runApp(const TargetClickApp());
}

class TargetClickApp extends StatelessWidget {
  const TargetClickApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ターゲットクリック',
      debugShowCheckedModeBanner: false, // 右上のDEBUG帯を消す
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.red,
          brightness: Brightness.dark,
        ),
      ),
      home: const GameScreen(),
    );
  }
}
