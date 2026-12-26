import 'package:flutter/foundation.dart' show ValueNotifier;

// Non-web fallback / testing stub.
final ValueNotifier<bool> soundBlocked = ValueNotifier(false);

void setSoundEnabled(bool enabled) {}

void preloadSound(String assetPath) {}

void playSound(String assetPath, {required double volume}) {}

void startLoop(String assetPath, {required double volume}) {}

void stopLoop(String assetPath) {}

void startMusic(
  String assetPath, {
  required double volume,
  List<String> unlockOnGesture = const [],
}) {}
