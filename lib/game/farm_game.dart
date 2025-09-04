import 'dart:ui';

import 'package:flame/camera.dart'; // World, CameraComponent
import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:my_farm/game/tile_iso.dart';

import 'world.dart'; // nơi định nghĩa WorldGame (thế giới ô ruộng của bạn)
import 'game_state.dart';

class FarmGame extends FlameGame with PanDetector, ScaleDetector {
  static const double tileSize = 64;

  final ValueNotifier<int> coins = ValueNotifier(100);

  late final World flameWorld; // World của Flame (KHÁC với WorldGame của bạn)
  late final CameraComponent cam; // Camera của Flame
  late final WorldGame worldGame; // Lớp "thế giới nông trại" của bạn
  late GameState state;

  // --- state phục vụ kéo/zoom ---
  Vector2? _panCamOrigin;
  Vector2? _panPointerOrigin;
  double _zoomOrigin = 1.0;

  late final List<List<IsoTile>> tiles;

  @override
  Color backgroundColor() => const Color(0xFFE8F5E9);

  @override
  Future<void> onLoad() async {
    // 1) Tạo World của Flame
    flameWorld = World();

    // 2) Camera fixed resolution => luôn có zoom hợp lệ (>0)
    cam = CameraComponent(world: flameWorld)
      ..viewfinder.anchor = Anchor.center
      ..viewfinder.position = Vector2.zero();

    // cam =
    //     CameraComponent.withFixedResolution(
    //         world: flameWorld,
    //         width: 200,
    //         height: 600,
    //       )
    //       ..viewfinder.anchor = Anchor.topLeft
    //       ..viewfinder.position = Vector2.zero();

    // 3) Add World + Camera vào game
    await addAll([flameWorld, cam]);

    // 4) Tạo WorldGame (thế giới ô ruộng của bạn) và add vào World của Flame
    worldGame = WorldGame(
      gridW: 60,
      gridH: 60,
      tileSize: tileSize,
      initialCrops: {},
    );
    await flameWorld.add(worldGame);
  }

  Future<void> plantAt(int gx, int gy) async {
    const int seedCost = 5;
    if (coins.value < seedCost) return;
    final planted = worldGame.plant(gx, gy);
    if (planted) {
      coins.value -= seedCost;
      await _save();
    }
  }

  Future<void> harvestAt(int gx, int gy) async {
    const int reward = 12;
    final harvested = worldGame.harvest(gx, gy);
    if (harvested) {
      coins.value += reward;
      await _save();
    }
  }

  Future<void> _save() async {
    state = GameState(coins: coins.value, crops: worldGame.exportCrops());
    await state.save();
  }

  // -----------------------------
  // KÉO (pan) để di chuyển camera
  // -----------------------------
  @override
  void onPanStart(DragStartInfo info) {
    _panCamOrigin = cam.viewfinder.position.clone();
    _panPointerOrigin = info.eventPosition.global.clone();
  }

  @override
  void onPanUpdate(DragUpdateInfo info) {
    if (_panCamOrigin == null || _panPointerOrigin == null) return;
    final dragDelta = info.eventPosition.global - _panPointerOrigin!;
    // Kéo tay sang phải -> camera nhìn qua trái => trừ delta
    cam.viewfinder.position = _panCamOrigin! - dragDelta;
  }

  @override
  void onPanEnd(DragEndInfo info) {
    _panCamOrigin = null;
    _panPointerOrigin = null;
  }

  // -----------------------------
  // PINCH để zoom in/out (tuỳ chọn)
  // -----------------------------
  @override
  void onScaleStart(ScaleStartInfo info) {
    _zoomOrigin = cam.viewfinder.zoom;
  }

  @override
  void onScaleUpdate(ScaleUpdateInfo info) {
    // Giới hạn zoom trong khoảng hợp lý
    final next = (_zoomOrigin * info.scale.global.x).clamp(0.5, 4.0);
    cam.viewfinder.zoom = next.toDouble();
  }

  // -----------------------------
}
