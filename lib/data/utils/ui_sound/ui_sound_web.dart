// ignore: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui_web' as ui_web;

import 'package:flutter/foundation.dart' show ValueNotifier;

/// One reusable, preloaded element per clip: no new element, network
/// request or decode per play.
final Map<String, html.AudioElement> _players = {};

/// Loops whose play() promise hasn't settled yet, so repeated start calls
/// (e.g. once per typed character) don't stack up play requests.
final Set<String> _pendingLoops = {};

/// Set when the browser refuses a loop because the visitor hasn't
/// interacted with the page yet; cleared by their first gesture.
bool _loopsBlocked = false;

/// True from the browser refusing the music until the visitor's first gesture
/// gets it playing.
final ValueNotifier<bool> soundBlocked = ValueNotifier(false);

/// The visitor's sound on/off choice. While off, nothing audible starts.
bool _soundEnabled = true;

void setSoundEnabled(bool enabled) {
  _soundEnabled = enabled;
  if (enabled) {
    _resumeMusic();
    return;
  }
  soundBlocked.value = false; // Nothing left for a tap to start.
  for (final asset in _players.keys) {
    // Clips being unlocked are muted and stop on their own.
    if (!_priming.contains(asset)) stopLoop(asset, fade: false);
  }
}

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

/// Clips currently being primed by [unlockSound] (playing muted).
final Set<String> _priming = {};

/// Unlocks [assetPath] for later playback. Must be called while handling a
/// user gesture. Chrome unlocks the whole page on the first gesture, but
/// Safari (and every iPhone browser) only lets an audio element play
/// unprompted after that element itself has played once inside a gesture.
/// This plays it muted and stops it straight away, so it stays silent.
void unlockSound(String assetPath) {
  final player = _playerFor(assetPath);
  if (!player.paused || _priming.contains(assetPath)) return;
  _priming.add(assetPath);
  player.muted = true;
  player
      .play()
      .then((_) {
        // A real play may have taken over meanwhile; leave it running.
        if (_priming.remove(assetPath)) {
          player
            ..pause()
            ..currentTime = 0;
        }
      })
      .catchError((Object _) {})
      .whenComplete(() {
        _priming.remove(assetPath);
        player.muted = false;
      });
}

/// Ends priming for [player] if it is in progress: unmutes it and stops the
/// priming step from pausing it, so a real play can use it straight away.
void _takeOverFromPriming(String assetPath, html.AudioElement player) {
  if (_priming.remove(assetPath)) player.muted = false;
}

void playSound(String assetPath, {required double volume}) {
  if (!_soundEnabled) return;
  final player = _playerFor(assetPath)..volume = volume;
  _takeOverFromPriming(assetPath, player);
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
  if (!_soundEnabled || (html.document.hidden ?? false)) return;
  final player = _playerFor(assetPath);
  _takeOverFromPriming(assetPath, player);
  // A fade-out in progress is cancelled and the loop carries on at full
  // volume, so stop/start in quick succession never leaves a gap.
  _fadeTimers.remove(assetPath)?.cancel();
  player
    ..loop = true
    ..volume = volume;
  if (!player.paused || _pendingLoops.contains(assetPath)) return;
  // Refused before the first gesture: don't retry on every animation step,
  // the first click / tap / key press clears this.
  if (_loopsBlocked) return;

  // Start somewhere new in the recording each time, so consecutive lines
  // don't replay the identical keystroke pattern.
  final duration = player.duration;
  if (duration.isFinite && duration > 2) {
    player.currentTime = _random.nextDouble() * (duration - 2);
  }
  _pendingLoops.add(assetPath);
  player
      .play()
      .catchError((Object _) => _loopsBlocked = true) // Until first gesture.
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

/// Effects still waiting for the visitor's first gesture to be unlocked.
final List<String> _effectsToUnlock = [];
final List<void Function()> _removeGestureListeners = [];

/// Events that count as a user gesture for the browser's autoplay rules
/// (pointerdown for mouse, pointerup/touchend for touch, keydown).
const _gestureEvents = ['pointerdown', 'pointerup', 'touchend', 'keydown'];

/// Starts [assetPath] as looping background music. Later calls do nothing,
/// so every screen can call this safely.
///
/// Browsers keep a page silent until the visitor's first click, tap or key
/// press, so the music also (re)tries on that first gesture anywhere on the
/// page, and the same gesture unlocks every clip in [unlockOnGesture] for
/// browsers that need each audio element unlocked separately (Safari, all
/// iPhone browsers).
void startMusic(
  String assetPath, {
  required double volume,
  List<String> unlockOnGesture = const [],
}) {
  if (_musicAsset != null) return;
  _musicAsset = assetPath;
  _playerFor(assetPath)
    ..loop = true
    ..volume = volume;
  _effectsToUnlock.addAll(unlockOnGesture);

  // Capture phase, so it runs even if the app stops an event from bubbling.
  for (final type in _gestureEvents) {
    void listener(html.Event _) => _onFirstGestures();
    html.window.addEventListener(type, listener, true);
    _removeGestureListeners.add(
      () => html.window.removeEventListener(type, listener, true),
    );
  }
  _resumeMusic();
}

void _onFirstGestures() {
  _loopsBlocked = false;
  for (final asset in _effectsToUnlock) {
    unlockSound(asset);
  }
  _effectsToUnlock.clear();
  _resumeMusic();
  _removeGestureListenersWhenDone();
}

/// The gesture listeners are only needed until the effects are unlocked and
/// the music is playing; after that they cost nothing.
void _removeGestureListenersWhenDone() {
  final music = _musicAsset == null ? null : _players[_musicAsset];
  if (_effectsToUnlock.isNotEmpty || music == null || music.paused) return;
  for (final remove in _removeGestureListeners) {
    remove();
  }
  _removeGestureListeners.clear();
}

/// Plays the music from where it was paused, unless sound is off, the tab is
/// hidden or a play request is already in flight.
void _resumeMusic() {
  final asset = _musicAsset;
  if (asset == null || !_soundEnabled) return;
  if (html.document.hidden ?? false) return;
  final player = _players[asset];
  if (player == null || !player.paused || _musicPlayPending) return;

  _musicPlayPending = true;
  player
      .play()
      .then((_) {
        soundBlocked.value = false;
        _removeGestureListenersWhenDone();
      })
      .catchError((Object error) {
        // Still blocked: the next gesture retries. Other failures (e.g. the
        // tab was hidden mid-request) are not something a tap would fix.
        if (_soundEnabled && '$error'.contains('NotAllowedError')) {
          soundBlocked.value = true;
        }
      })
      .whenComplete(() => _musicPlayPending = false);
}
