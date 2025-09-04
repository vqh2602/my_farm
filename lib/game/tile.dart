// import 'package:flame/components.dart';
// import 'package:flame/events.dart';
// import 'package:flame/input.dart';
// import 'package:flutter/painting.dart';
// import 'crop.dart';
// import 'farm_game.dart';

// class Tile extends PositionComponent with TapCallbacks, HasGameRef<FarmGame> {
//   final int gx;
//   final int gy;
//   final double tileSize;
//   Crop? crop;

//   Tile({required this.gx, required this.gy, required this.tileSize});

//   @override
//   Future<void> onLoad() async {
//     position = Vector2(gx * tileSize, gy * tileSize);
//     size = Vector2.all(tileSize);
//   }

//   @override
//   void render(Canvas canvas) {
//     // Đất trống: nền xanh nhạt, có viền
//     final rect = size.toRect();
//     final ground = Paint()..color = const Color(0xFF9CCC65);
//     final border = Paint()
//       ..color = const Color(0xFF558B2F)
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 1.5;
//     canvas.drawRect(rect, ground);
//     canvas.drawRect(rect, border);
//   }

//   @override
//   void onTapUp(TapUpEvent event) {
//     if (crop == null) {
//       gameRef.plantAt(gx, gy);
//     } else if (crop!.isReady) {
//       gameRef.harvestAt(gx, gy);
//     }
//   }

//   bool plantNow() {
//     if (crop != null) return false;
//     crop = Crop.now();
//     add(crop!);
//     return true;
//   }

//   void plantFromData(CropData data) {
//     crop = Crop.fromData(data);
//     add(crop!);
//   }

//   bool harvestIfReady() {
//     if (crop == null || !crop!.isReady) return false;
//     crop!.removeFromParent();
//     crop = null;
//     return true;
//   }

//   CropData? currentCropData() => crop?.toData();
// }
