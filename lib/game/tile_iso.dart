import 'package:flame/collisions.dart';
import 'package:flame/components.dart';
import 'package:flame/events.dart'; // TapCallbacks
import 'package:flame/input.dart'; // PolygonHitbox, GestureHitboxes
import 'package:flutter/painting.dart';
import 'farm_game.dart';
import 'crop_iso.dart';

class IsoTile extends PositionComponent
    with TapCallbacks, HasGameRef<FarmGame>, GestureHitboxes {
  final int gx;
  final int gy;
  final double tileW;
  final double tileH;

  IsoCrop? crop;

  IsoTile({
    required this.gx,
    required this.gy,
    required this.tileW,
    required this.tileH,
  }) {
    // Ô nằm "thấp" (x+y lớn) sẽ vẽ trên cùng và nhận tap trước
    priority = (gx + gy) * 10;
    anchor = Anchor.topCenter;
  }

  static Vector2 gridToScreen(int x, int y, double w, double h) {
    final sx = (x - y) * (w / 2);
    final sy = (x + y) * (h / 2);
    return Vector2(sx, sy);
  }

  @override
  Future<void> onLoad() async {
    size = Vector2(tileW, tileH);
    position = gridToScreen(gx, gy, tileW, tileH);

    // === Hitbox hình thoi khớp với phần vẽ ===
    final halfW = tileW / 2;
    final halfH = tileH / 2;
    const eps = 0.5; // co nhẹ để tránh tap trúng đúng mép chung giữa 2 ô

    add(
      PolygonHitbox([
        Vector2(halfW, 0 + eps), // đỉnh trên
        Vector2(tileW - eps, halfH), // phải
        Vector2(halfW, tileH - eps), // dưới
        Vector2(0 + eps, halfH), // trái
      ])..renderShape = false, // bật true khi debugMode để nhìn hitbox
    );
  }

  @override
  void render(Canvas canvas) {
    final halfW = size.x / 2, halfH = size.y / 2;
    Color groundColor = const Color(0xFF9CCC65);
    if (crop != null) {
      switch (crop!.stage) {
        case 0:
          groundColor = const Color(0xFF8BC34A);
          break;
        case 1:
          groundColor = const Color(0xFF43A047);
          break;
        default:
          groundColor = const Color(0xFFFFEE58);
          break;
      }
    }
    final ground = Paint()..color = groundColor;
    final border = Paint()
      ..color = const Color(0xFF558B2F)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final path = Path()
      ..moveTo(halfW, 0)
      ..lineTo(size.x, halfH)
      ..lineTo(halfW, size.y)
      ..lineTo(0, halfH)
      ..close();

    canvas.drawPath(path, ground);
    canvas.drawPath(path, border);
  }

  // State đơn giản
  bool plantNow() {
    if (crop != null) return false;
    crop = IsoCrop.now();
    return true;
  }

  bool harvestIfReady() {
    if (crop == null || !crop!.isReady) return false;
    crop = null;
    return true;
  }

  bool get isReady => crop?.isReady ?? false;

  @override
  void onTapUp(TapUpEvent event) {
    if (crop == null) {
      gameRef.plantAt(gx, gy);
    } else if (crop!.isReady) {
      gameRef.harvestAt(gx, gy);
    }
  }
}
