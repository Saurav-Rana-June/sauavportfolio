import 'package:flutter/foundation.dart'
    show ValueListenable, ValueNotifier, VoidCallback;
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound_stub.dart'
    if (dart.library.html) 'package:saurav_portfolio/data/utils/ui_sound/ui_sound_web.dart'
    as helper;

/// Short UI sound effects.
///
/// Each clip is decoded once into a single preloaded audio element and
/// replayed from the start. Calls to the same sound closer together than
/// [_minGap] are dropped, so sweeping the cursor across a stack of cards gives
/// one clean tick instead of a burst of overlapping clips. On non-web
/// platforms (and in tests) playback is a no-op.
enum UiSound {
  /// About me focus cards and Tech Stack tiles.
  cardHover('assets/sounds/about_me_cards_hover_sound.mp3'),

  /// Career Journey cards and Project cards.
  careerHover('assets/sounds/career_cards_hover_sound.mp3'),

  /// Opening a Project card.
  projectSelect('assets/sounds/project_cards_select_sound.mp3'),

  /// Career Journey card collapse / expand, and every other button click.
  click('assets/sounds/career_cards_collapse_sound.mp3'),

  /// Continuous keyboard recording looped under the hero's typing text.
  /// Use [startLoop] / [stopLoop], not [play].
  typing('assets/sounds/keyboard_typing_sound.mp3'),

  /// Looping background music for the home and project details screens.
  /// Use [startMusic], not [play].
  bgMusic('assets/sounds/bg_music.mp3');

  const UiSound(this.asset);

  final String asset;

  static const Duration _minGap = Duration(milliseconds: 90);
  static const double _volume = 0.5;
  static final Map<UiSound, DateTime> _lastPlayed = {};

  /// True while the browser refuses to play audio because the visitor hasn't
  /// clicked, tapped or pressed a key yet. Always false off the web.
  static ValueListenable<bool> get blocked => helper.soundBlocked;

  static final ValueNotifier<bool> _enabled = ValueNotifier(true);

  /// Whether the visitor has sound switched on.
  static ValueListenable<bool> get enabled => _enabled;

  /// Switches every sound on or off. Switching off silences whatever is
  /// playing; switching back on resumes the music where it left off.
  static void setEnabled(bool value) {
    _enabled.value = value;
    helper.setSoundEnabled(value);
  }

  /// Starts fetching and decoding the clip so the first play isn't delayed.
  /// Safe to call repeatedly: the element is created only once.
  void preload() => helper.preloadSound(asset);

  void play() {
    final now = DateTime.now();
    final last = _lastPlayed[this];
    if (last != null && now.difference(last) < _minGap) return;
    _lastPlayed[this] = now;
    helper.playSound(asset, volume: _volume);
  }

  /// Kept well under the effects volume: a soft background texture.
  static const double _loopVolume = 0.15;

  /// Starts looping this clip, or does nothing if it is already playing.
  /// Cheap enough to call on every animation step. Does nothing while the
  /// browser tab is hidden.
  void startLoop() => helper.startLoop(asset, volume: _loopVolume);

  /// Fades out and stops a loop started with [startLoop].
  void stopLoop() => helper.stopLoop(asset);

  /// Background music at half the track's own level, so it sits under the
  /// UI sounds instead of competing with them.
  static const double _musicVolume = 0.01;

  /// Starts this clip as looping background music. Only the first call does
  /// anything, so each screen can call it: the music keeps playing (never
  /// restarts) when navigating between screens. Begins on the visitor's
  /// first click, tap or key press if the browser blocks autoplay, pauses
  /// while the tab is hidden and resumes where it left off. That same first
  /// gesture also unlocks every sound effect, so Safari and iPhone browsers
  /// (which unlock each clip separately) play hovers right away too.
  void startMusic() => helper.startMusic(
    asset,
    volume: _musicVolume,
    unlockOnGesture: [
      for (final sound in values)
        if (sound != this) sound.asset,
    ],
  );

  /// Returns [action] wrapped to play this sound first. Also preloads the
  /// clip (a cheap map lookup after the first call), so any button built
  /// with it is ready before the first click.
  VoidCallback withSound(VoidCallback action) {
    preload();
    return () {
      play();
      action();
    };
  }
}
