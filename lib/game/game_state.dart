import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'crop.dart';

class GameState {
  final int coins;
  final Map<String, CropData> crops; // key: "x:y"

  GameState({required this.coins, required this.crops});

  static const _key = 'farm_state_v1';

  static Future<GameState> load() async {
    final pref = await SharedPreferences.getInstance();
    final raw = pref.getString(_key);
    if (raw == null) {
      return GameState(coins: 100, crops: {});
    }
    final map = jsonDecode(raw) as Map<String, dynamic>;
    final coins = map['coins'] as int;
    final cropsMap = <String, CropData>{};
    final cropsRaw = map['crops'] as Map<String, dynamic>;
    for (final e in cropsRaw.entries) {
      cropsMap[e.key] = CropData.fromJson(
        Map<String, dynamic>.from(e.value as Map),
      );
    }
    return GameState(coins: coins, crops: cropsMap);
  }

  Future<void> save() async {
    final pref = await SharedPreferences.getInstance();
    final data = {
      'coins': coins,
      'crops': crops.map((k, v) => MapEntry(k, v.toJson())),
    };
    await pref.setString(_key, jsonEncode(data));
  }
}
