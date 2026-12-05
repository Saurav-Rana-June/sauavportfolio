// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

/// One reusable, preloaded element per clip: no new element, network
/// request or decode per play.
final Map<String, html.AudioElement> _players = {};

html.AudioElement _playerFor(String assetPath) {
  return _players.putIfAbsent(assetPath, () {
    // Resolves against the app's base href, like Image.asset does.
    final url = ui_web.assetManager.getAssetUrl(assetPath);
    return html.AudioElement(url)
      ..preload = 'auto'
      ..load();
  });
}

void preloadSound(String assetPath) => _playerFor(assetPath);

void playSound(String assetPath, {required double volume}) {
  final player = _playerFor(assetPath)..volume = volume;
  // Rewind so a quick replay restarts the clip instead of being ignored.
  if (!player.paused) player.pause();
  player.currentTime = 0;
  // Browsers block audio until the visitor has interacted with the page
  // (click, tap or key press); hovering alone does not count. The rejected
  // play() is expected then and must not surface as an error.
  player.play().catchError((Object _) {});
}
