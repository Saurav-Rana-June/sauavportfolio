// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui_web' as ui_web;

/// One reusable, preloaded element per clip: no new element, network
/// request or decode per play.
final Map<String, html.AudioElement> _players = {};

/// Loops whose play() promise hasn't settled yet, so repeated start calls
/// (e.g. once per typed character) don't stack up play requests.
final Set<String> _pendingLoops = {};
final Map<String, Timer> _fadeTimers = {};
final math.Random _random = math.Random();
StreamSubscription<html.Event>? _visibilitySub;

html.AudioElement _playerFor(String assetPath) {
  _visibilitySub ??= html.document.onVisibilityChange.listen((_) {
    // Never keep a loop running in a background tab. Background music picks
    // up where it left off when the tab is shown again; the typing loop
    // restarts on its own with the next typed character.
    if (html.document.hidden ?? false) {
      for (final asset in _players.keys) {
        if (_players[asset]!.loop) stopLoop(asset, fade: false);
      }
    } else {
      _resumeMusic();
    }
  });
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

/// Starts looping [assetPath], or does nothing if it is already playing.
/// Cheap enough to call on every animation step.
void startLoop(String assetPath, {required double volume}) {
  if (html.document.hidden ?? false) return;
  final player = _playerFor(assetPath);
  // A fade-out in progress is cancelled and the loop carries on at full
  // volume, so stop/start in quick succession never leaves a gap.
  _fadeTimers.remove(assetPath)?.cancel();
  player
    ..loop = true
    ..volume = volume;
  if (!player.paused || _pendingLoops.contains(assetPath)) return;

  // Start somewhere new in the recording each time, so consecutive lines
  // don't replay the identical keystroke pattern.
  final duration = player.duration;
  if (duration.isFinite && duration > 2) {
    player.currentTime = _random.nextDouble() * (duration - 2);
  }
  _pendingLoops.add(assetPath);
  player
      .play()
      .catchError((Object _) {}) // Blocked until the first interaction.
      .whenComplete(() => _pendingLoops.remove(assetPath));
}

/// Stops a loop started with [startLoop] with a short fade, so the last
/// keystroke trails off instead of being cut mid-click.
void stopLoop(String assetPath, {bool fade = true}) {
  final player = _players[assetPath];
  if (player == null || player.paused) return;
  if (fade && _fadeTimers.containsKey(assetPath)) {
    return; // Already fading out; repeated stop calls must not restart it.
  }
  _fadeTimers.remove(assetPath)?.cancel();
  if (!fade) {
    player.pause();
    return;
  }
  const steps = 6; // ~90 ms in 15 ms steps.
  final startVolume = player.volume;
  var step = 0;
  _fadeTimers[assetPath] = Timer.periodic(const Duration(milliseconds: 15), (
    timer,
  ) {
    step++;
    if (step >= steps) {
      timer.cancel();
      _fadeTimers.remove(assetPath);
      player
        ..pause()
        ..volume = startVolume;
      return;
    }
    player.volume = startVolume * (1 - step / steps);
  });
}

// ───────────────────────────── Background music ─────────────────────────────

/// The music track, once started. One element for the whole app, so moving
/// between screens never restarts or doubles it.
String? _musicAsset;
bool _musicPlayPending = false;
final List<void Function()> _removeUnlockListeners = [];

/// Events that count as a user gesture for the browser's autoplay rules
/// (pointerdown for mouse, pointerup/touchend for touch, keydown).
const _unlockEvents = ['pointerdown', 'pointerup', 'touchend', 'keydown'];

/// Starts [assetPath] as looping background music. Later calls do nothing,
/// so every screen can call this safely.
void startMusic(String assetPath, {required double volume}) {
  if (_musicAsset != null) return;
  _musicAsset = assetPath;
  _playerFor(assetPath)
    ..loop = true
    ..volume = volume;

  // Browsers refuse to play audio before the visitor interacts with the
  // page, so also retry on the first gesture anywhere. Capture phase, so it
  // runs even if the app stops an event from bubbling.
  for (final type in _unlockEvents) {
    void listener(html.Event _) => _resumeMusic();
    html.window.addEventListener(type, listener, true);
    _removeUnlockListeners.add(
      () => html.window.removeEventListener(type, listener, true),
    );
  }
  _resumeMusic();
}

/// Plays the music from where it was paused, unless the tab is hidden or a
/// play request is already in flight.
void _resumeMusic() {
  final asset = _musicAsset;
  if (asset == null || (html.document.hidden ?? false)) return;
  final player = _players[asset];
  if (player == null || !player.paused || _musicPlayPending) return;

  _musicPlayPending = true;
  player
      .play()
      .then((_) {
        // Playback is allowed now; the gesture listeners are not needed.
        for (final remove in _removeUnlockListeners) {
          remove();
        }
        _removeUnlockListeners.clear();
      })
      .catchError((Object _) {}) // Still blocked: the next gesture retries.
      .whenComplete(() => _musicPlayPending = false);
}
