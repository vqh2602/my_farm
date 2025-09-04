// world.dart
import 'package:flame/components.dart';
import 'tile_iso.dart';
import 'crop.dart';

class WorldGame extends PositionComponent {
  final int gridW;
  final int gridH;
  final double tileSize;
  final Map<String, CropData> initialCrops;

  late final double tileW;
  late final double tileH;

  late final List<List<IsoTile>> tiles;

  WorldGame({
    required this.gridW,
    required this.gridH,
    required this.tileSize,
    required this.initialCrops,
  }) {
    tileW = tileSize * 2; // ví dụ 128
    tileH = tileSize; // ví dụ 64
  }

  @override
  Future<void> onLoad() async {
    final worldW = (gridW + gridH) * (tileW / 2);
    final worldH = (gridW + gridH) * (tileH / 2);
    size = Vector2(worldW, worldH);
    position = Vector2.zero();
    anchor = Anchor.topLeft;

    tiles = List.generate(
      gridH,
      (y) => List.generate(
        gridW,
        (x) => IsoTile(gx: x, gy: y, tileW: tileW, tileH: tileH),
      ),
    );

    for (final row in tiles) {
      for (final t in row) {
        await add(t);
      }
    }
  }

  // ====== BỔ SUNG: tra cứu ô ======
  IsoTile? tileAt(int gx, int gy) {
    if (!_inBounds(gx, gy)) return null;
    return tiles[gy][gx]; // chú ý thứ tự [gy][gx]
  }

  bool hasCropAt(int gx, int gy) => tileAt(gx, gy)?.crop != null;
  bool isReadyAt(int gx, int gy) => tileAt(gx, gy)?.isReady ?? false;

  // ====== API gieo/thu ======
  bool plant(int gx, int gy) {
    if (!_inBounds(gx, gy)) return false;
    return tiles[gy][gx].plantNow();
  }

  bool harvest(int gx, int gy) {
    if (!_inBounds(gx, gy)) return false;
    return tiles[gy][gx].harvestIfReady();
  }

  Map<String, CropData> exportCrops() {
    // TODO: serialize crop của từng tile nếu cần
    return {};
  }

  bool _inBounds(int gx, int gy) =>
      gx >= 0 && gy >= 0 && gx < gridW && gy < gridH;
}
