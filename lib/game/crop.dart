import 'package:flame/components.dart';
import 'package:flutter/painting.dart';

/// Cây có 3 giai đoạn: seedling -> growing -> ready
class Crop extends PositionComponent {
  static const stageDurations = [
    Duration(seconds: 8), // seedling
    Duration(seconds: 10), // growing
    // sau đó là ready
  ];

  final DateTime plantedAt;

  Crop._(this.plantedAt);

  factory Crop.now() => Crop._(DateTime.now());

  factory Crop.fromData(CropData data) =>
      Crop._(DateTime.fromMillisecondsSinceEpoch(data.plantedAtMs));

  @override
  Future<void> onLoad() async {
    // Đảm bảo crop lấp đầy ô Tile
    if (parent is PositionComponent) {
      size = (parent as PositionComponent).size.clone();
    } else {
      size = Vector2.all(64); // Setting the size of the component
    }
  }

  Duration get age => DateTime.now().difference(plantedAt);

  int get stage {
    final s0 = stageDurations[0];
    final s1 = stageDurations[1];
    if (age < s0) return 0;
    if (age < s0 + s1) return 1;
    return 2; // ready
  }

  bool get isReady => stage >= 2;

  @override
  void render(Canvas canvas) {
    final rect = size.toRect().deflate(8);
    final colors = [
      const Color(0xFF8BC34A), // stage 0
      const Color(0xFF43A047), // stage 1
      const Color(0xFFFFEE58), // ready (vàng)
    ];
    final paint = Paint()..color = colors[stage];
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(8)),
      paint,
    );
  }

  CropData toData() => CropData(plantedAtMs: plantedAt.millisecondsSinceEpoch);
}

class CropData {
  final int plantedAtMs;
  CropData({required this.plantedAtMs});

  Map<String, dynamic> toJson() => {'plantedAtMs': plantedAtMs};
  factory CropData.fromJson(Map<String, dynamic> j) =>
      CropData(plantedAtMs: j['plantedAtMs'] as int);
}
