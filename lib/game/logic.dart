// =============================================================
// logic.dart
// 「当たり判定」と「難易度」だけを集めた純粋ロジック。
// 画面には触れないので、自動テストもしやすくなっています。
// =============================================================

import 'models.dart';

// 点(px,py)が円（中心 cx,cy・半径 r）の中にあるか（＝的に当たったか）
bool pointInCircle(double px, double py, double cx, double cy, double r) {
  final dx = px - cx;
  final dy = py - cy;
  return dx * dx + dy * dy <= r * r;
}

// 経過時間に応じた的の寿命（秒）。経つほど短くなる（下限あり）。
double lifeFor(double elapsedSec) {
  final value = World.lifeStart - elapsedSec * 0.02;
  return value < World.lifeMin ? World.lifeMin : value;
}

// 経過時間に応じた出現間隔（秒）。経つほど短くなる（下限あり）。
double spawnInterval(double elapsedSec) {
  final value = World.spawnIntervalStart - elapsedSec * 0.012;
  return value < World.spawnIntervalMin ? World.spawnIntervalMin : value;
}
