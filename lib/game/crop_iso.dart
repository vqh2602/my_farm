import 'package:flame/components.dart';

/// Cây trồng đơn giản: có 3 giai đoạn theo thời gian.
/// Không dùng sprite, chỉ đổi màu để bạn thấy ngay sự thay đổi.
class IsoCrop extends Component {
  final DateTime plantedAt;

  IsoCrop._(this.plantedAt);

  factory IsoCrop.now() => IsoCrop._(DateTime.now());

  Duration get age => DateTime.now().difference(plantedAt);

  /// Thời gian từng giai đoạn (bạn điều chỉnh tùy ý)
  static const stageDurations = [
    Duration(seconds: 6), // seedling
    Duration(seconds: 8), // growing
    // sau đó là ready
  ];

  /// 0 = seedling, 1 = growing, 2 = ready
  int get stage {
    final s0 = stageDurations[0];
    final s1 = stageDurations[1];
    if (age < s0) return 0;
    if (age < s0 + s1) return 1;
    return 2;
  }

  bool get isReady => stage >= 2;
}
