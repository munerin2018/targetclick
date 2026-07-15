// 当たり判定・難易度（logic.dart）の自動テストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:targetclick/game/logic.dart';
import 'package:targetclick/game/models.dart';

void main() {
  group('当たり判定', () {
    test('円の中なら当たり', () {
      expect(pointInCircle(100, 100, 100, 100, 28), isTrue);
    });
    test('円の外なら外れ', () {
      expect(pointInCircle(200, 100, 100, 100, 28), isFalse);
    });
  });

  group('難易度', () {
    test('時間が経つと寿命が短くなる', () {
      expect(lifeFor(20) < lifeFor(0), isTrue);
    });
    test('寿命は下限を下回らない', () {
      expect(lifeFor(10000), World.lifeMin);
    });
    test('時間が経つと出現間隔が短くなる', () {
      expect(spawnInterval(20) < spawnInterval(0), isTrue);
    });
    test('出現間隔は下限を下回らない', () {
      expect(spawnInterval(10000), World.spawnIntervalMin);
    });
  });
}
