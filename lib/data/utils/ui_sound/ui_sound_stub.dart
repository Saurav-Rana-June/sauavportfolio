// Non-web fallback / testing stub.
void preloadSound(String assetPath) {}

void playSound(String assetPath, {required double volume}) {}

void startLoop(String assetPath, {required double volume}) {}

void stopLoop(String assetPath) {}

void startMusic(
  String assetPath, {
  required double volume,
  List<String> unlockOnGesture = const [],
}) {}
