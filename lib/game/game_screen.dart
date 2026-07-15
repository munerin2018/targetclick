// =============================================================
// game_screen.dart
// ターゲットクリックの本体。表示と進行（ready→playing→gameOver）。
//
// ・ランダムに現れて縮んでいく的を、消える前にクリック
// ・命中で得点。30秒の制限時間で何個当てられるか
// ・時間が経つほど的の寿命が短く・出現が速くなる
// 当たり判定は logic.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import 'logic.dart';
import 'models.dart';
import 'target_painter.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;
  final Random _random = Random();

  GameState _state = GameState.ready;

  final List<Target> _targets = [];
  double _spawnTimer = 0;
  double _elapsed = 0;
  double _timeLeft = World.timeLimitSec.toDouble();
  int _score = 0;
  int _hits = 0;
  int _misses = 0;

  Offset? _flash;
  double _flashT = 0;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  void _startGame() {
    setState(() {
      _targets.clear();
      _spawnTimer = 0;
      _elapsed = 0;
      _timeLeft = World.timeLimitSec.toDouble();
      _score = 0;
      _hits = 0;
      _misses = 0;
      _flashT = 0;
      _state = GameState.playing;
    });
  }

  // ===========================================================
  // メインループ
  // ===========================================================
  void _onTick(Duration elapsed) {
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    if (_flashT > 0) _flashT -= dt * 3;
    if (_state != GameState.playing) return;
    if (dt <= 0 || dt > 0.05) return;

    _elapsed += dt;

    // 出現
    _spawnTimer += dt;
    if (_spawnTimer >= spawnInterval(_elapsed) &&
        _targets.length < World.maxOnScreen) {
      _spawnTimer = 0;
      _spawnTarget();
    }

    // 寿命を減らし、切れたら消す（＝見逃し）
    for (final t in _targets) {
      t.ttl -= dt;
    }
    final expired = _targets.where((t) => t.ttl <= 0).length;
    if (expired > 0) {
      _misses += expired;
      _targets.removeWhere((t) => t.ttl <= 0);
    }

    // 時間
    _timeLeft -= dt;
    if (_timeLeft <= 0) {
      _timeLeft = 0;
      setState(() => _state = GameState.gameOver);
      return;
    }

    setState(() {});
  }

  void _spawnTarget() {
    final x = World.margin + _random.nextDouble() * (World.width - World.margin * 2);
    final y = World.margin + _random.nextDouble() * (World.height - World.margin * 2);
    _targets.add(Target(
      pos: Offset(x, y),
      maxRadius: World.targetRadius,
      life: lifeFor(_elapsed),
      color: World.palette[_random.nextInt(World.palette.length)],
    ));
  }

  // クリック（タップ位置の的を当てる）
  void _fire(Offset point) {
    if (_state != GameState.playing) return;
    _flash = point;
    _flashT = 1.0;

    for (final t in _targets) {
      if (pointInCircle(point.dx, point.dy, t.pos.dx, t.pos.dy, t.radius)) {
        setState(() {
          _score += World.hitPoints;
          _hits++;
          _targets.remove(t);
        });
        return;
      }
    }
    setState(() {});
  }

  // ===========================================================
  // 画面
  // ===========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF10171F),
      body: SafeArea(
        child: Column(
          children: [
            _buildHud(),
            Expanded(child: Center(child: _buildField())),
          ],
        ),
      ),
    );
  }

  Widget _buildHud() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('得点 $_score',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          Text('命中 $_hits / 見逃し $_misses',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
          Text('残り ${_timeLeft.ceil()} 秒',
              style: const TextStyle(color: Colors.amber, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildField() {
    return AspectRatio(
      aspectRatio: World.width / World.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final scale = constraints.maxWidth / World.width;
          return GestureDetector(
            onTapDown: (d) => _fire(d.localPosition / scale),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: const Color(0xFF0A0E14),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(
                      painter: TargetPainter(
                        targets: _targets,
                        flash: _flash,
                        flashT: _flashT.clamp(0, 1).toDouble(),
                      ),
                    ),
                  ),
                  if (_state == GameState.ready) _buildStartOverlay(),
                  if (_state == GameState.gameOver)
                    _buildOverlay('⏰ タイムアップ', '命中 $_hits 個・得点 $_score'),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------
  // オーバーレイ
  // -----------------------------------------------------------
  Widget _buildStartOverlay() {
    return _overlayBox(
      title: '🎯 ターゲットクリック',
      lines: const [
        '現れる的を、消える前にクリック！',
        '30秒で何個当てられるか',
      ],
    );
  }

  Widget _buildOverlay(String title, String sub) =>
      _overlayBox(title: title, lines: [sub]);

  Widget _overlayBox({required String title, required List<String> lines}) {
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: 0.7),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              for (final line in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 12),
                  child: Text(line,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 14)),
                ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: _startGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  foregroundColor: Colors.black,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                  textStyle: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                child: Text(_state == GameState.ready ? 'Start Game' : 'Restart'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
