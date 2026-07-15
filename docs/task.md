## 完了

* Flutter（Web）プロジェクトの初期化（パッケージ名 `targetclick`）
* 当たり判定・難易度ロジック（純粋ロジック）
* ゲーム本体（Tickerループ・的の出現/縮小/寿命・命中・見逃し・難易度上昇）
* 操作（タップ/クリックで的を撃つ）
* プレイ領域の描画（的・着弾の光／論理座標を自動スケール）
* スタート／結果オーバーレイ・HUD（得点・命中/見逃し・残り時間）
* `flutter analyze` クリア / テスト合格（widget＋ロジック）/ Webビルド成功

## 作業中

* 動作確認・調整（寿命・出現頻度バランス）

## 未着手

### Phase 4: ブラッシュアップ
* [ ] 効果音・命中エフェクト
* [ ] コンボ／連続命中ボーナス
* [ ] 高得点の小さい的など種類追加
* [ ] ハイスコアの保存
* [ ] Web版としての最適化

## メモ
* 起動: `run.bat` をダブルクリック（または `flutter run -d chrome`）
* 主要コード:
  * `lib/main.dart` … 入口・テーマ
  * `lib/game/models.dart` … 状態・世界定数（World）・Target
  * `lib/game/logic.dart` … 当たり判定・難易度（純粋ロジック）
  * `lib/game/target_painter.dart` … プレイ領域の描画
  * `lib/game/game_screen.dart` … ゲーム本体（Ticker・操作・進行）
* テスト:
  * `test/widget_test.dart` … 開始画面
  * `test/logic_test.dart` … 当たり判定・難易度
