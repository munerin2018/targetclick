// =============================================================
// target_painter.dart
// プレイ領域（的・着弾の光）を描く部品です。
// 論理座標（World）を CustomPaint の大きさに合わせて拡大して描きます。
// =============================================================

import 'package:flutter/material.dart';

import 'models.dart';

class TargetPainter extends CustomPainter {
  final List<Target> targets;
  final Offset? flash; // 直前に当てた場所
  final double flashT; // 光の残り（0〜1）

  TargetPainter({
    required this.targets,
    required this.flash,
    required this.flashT,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / World.width;

    // 的（同心円のマト）
    for (final t in targets) {
      final c = t.pos * scale;
      final r = t.radius * scale;
      if (r <= 0) continue;
      canvas.drawCircle(c, r, Paint()..color = t.color);
      canvas.drawCircle(c, r * 0.66, Paint()..color = Colors.white);
      canvas.drawCircle(c, r * 0.33, Paint()..color = t.color);
    }

    // 当てたときの光
    if (flash != null && flashT > 0) {
      final f = flash! * scale;
      canvas.drawCircle(
        f,
        (1 - flashT) * 20 * scale + 4,
        Paint()
          ..color = Colors.yellowAccent.withValues(alpha: flashT)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3 * scale,
      );
    }
  }

  @override
  bool shouldRepaint(covariant TargetPainter oldDelegate) => true;
}
