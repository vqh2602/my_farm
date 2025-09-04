import 'package:flame/flame.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';
import 'game/farm_game.dart';
import 'ui/hud.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Flame.device.fullScreen();
  final game = FarmGame()..debugMode = true;
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: GameWidget(
          game: game,
          overlayBuilderMap: {
            'HUD': (context, Game game) => Hud(game: game as FarmGame),
          },
          initialActiveOverlays: const ['HUD'],
        ),
      ),
    ),
  );
}
