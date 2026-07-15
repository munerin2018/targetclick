// =============================================================
// models.dart
// ターゲットクリックで使うデータの形と、ゲーム世界の固定値です。
// 当たり判定は logic.dart、画面は game_screen.dart に分けています。
// =============================================================

import 'package:flutter/material.dart';

// ゲームの進行段階
//   ready    … 開始前
//   playing  … プレイ中
//   gameOver … 時間切れ（結果表示）
enum GameState { ready, playing, gameOver }

// 的（ターゲット）
//   pos       … 位置
//   maxRadius … 最大の半径
//   life      … 寿命（秒・固定）
//   ttl       … 残り寿命（0で消える）
//   color     … 色
class Target {
  final Offset pos;
  final double maxRadius;
  final double life;
  double ttl;
  final Color color;

  Target({
    required this.pos,
    required this.maxRadius,
    required this.life,
    required this.color,
  }) : ttl = life;

  // いまの半径（残り寿命に応じて縮む）
  double get radius => maxRadius * (ttl / life);
}

// ゲーム世界の大きさ・各種パラメータ（画面サイズに依存しない論理座標）
class World {
  static const double width = 420;
  static const double height = 460;

  static const double targetRadius = 28; // 出現時の半径
  static const double margin = 36; // 端の余白（的がはみ出さないように）

  // 寿命（時間が経つと短くなる＝難しくなる）
  static const double lifeStart = 1.3;
  static const double lifeMin = 0.6;

  // 出現間隔
  static const double spawnIntervalStart = 0.75;
  static const double spawnIntervalMin = 0.35;

  static const int maxOnScreen = 4; // 同時に出る最大数
  static const int timeLimitSec = 30; // 制限時間
  static const int hitPoints = 10; // 命中の得点

  // 的の色
  static const List<Color> palette = [
    Color(0xFFE53935),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00897B),
  ];
}
