import 'dart:async';
import 'package:flutter/material.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/widgets/animations/pause_when_offscreen.dart';

class AnimatedTypingText extends StatefulWidget {
  const AnimatedTypingText({
    super.key,
    required this.texts,
    required this.style,
    this.typingSpeed = const Duration(milliseconds: 80),
    this.deletingSpeed = const Duration(milliseconds: 40),
    this.delayBetweenTexts = const Duration(milliseconds: 1800),
    this.typingSound = false,
  });

  final List<String> texts;
  final TextStyle style;
  final Duration typingSpeed;
  final Duration deletingSpeed;
  final Duration delayBetweenTexts;

  /// Plays a soft keyboard loop while (and only while) a line is being typed
  /// and this text is actually visible. Silent while deleting and pausing.
  final bool typingSound;

  @override
  State<AnimatedTypingText> createState() => _AnimatedTypingTextState();
}

class _AnimatedTypingTextState extends State<AnimatedTypingText>
    with PauseWhenOffscreen {
  int _currentTextIndex = 0;
  String _currentDisplayedText = '';
  bool _isDeleting = false;
  Timer? _typingTimer;
  bool _showCursor = true;
  Timer? _cursorTimer;

  /// Timers ignore [TickerMode], so mirror it by hand: while this widget is
  /// hidden (a covered route, the flipped side of a card) the timers skip
  /// their steps instead of rebuilding and relaying out text nobody sees.
  bool _animationsEnabled = true;

  /// The page this text is on.
  ModalRoute<dynamic>? _route;

  /// True from the first typed character until the line is complete.
  bool _isTypingLine = false;

  @override
  void initState() {
    super.initState();
    if (widget.typingSound) UiSound.typing.preload();
    if (widget.texts.isNotEmpty) {
      _startTyping();
    }
    _startCursorBlink();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _animationsEnabled = TickerMode.of(context);
    _route = ModalRoute.of(context);
    _syncTypingSound();
  }

  @override
  void onVisibilityChanged(bool visible) => _syncTypingSound();

  @override
  void dispose() {
    _typingTimer?.cancel();
    _cursorTimer?.cancel();
    if (widget.typingSound) UiSound.typing.stopLoop();
    super.dispose();
  }

  /// Keyboard sound plays only while a line is being typed, the animation is
  /// running (front face showing, route not covered) and the text is on
  /// screen. Called on every change of those, and on every typed character
  /// so it resumes promptly (e.g. after the first click unlocks audio).
  ///
  /// The route is read live rather than relying on [TickerMode] alone, which
  /// only updates when a frame is drawn: these timers keep running when the
  /// browser stops drawing, and would keep typing under another page.
  void _syncTypingSound() {
    if (!widget.typingSound) return;
    final isCurrentPage = _route?.isCurrent ?? true;
    if (_isTypingLine && _animationsEnabled && isCurrentPage && isOnscreen) {
      UiSound.typing.startLoop();
    } else {
      UiSound.typing.stopLoop();
    }
  }

  void _startCursorBlink() {
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (mounted && _animationsEnabled) {
        setState(() {
          _showCursor = !_showCursor;
        });
      }
    });
  }

  void _startTyping() {
    if (widget.texts.isEmpty) return;

    final fullText = widget.texts[_currentTextIndex];

    _typingTimer = Timer.periodic(
      _isDeleting ? widget.deletingSpeed : widget.typingSpeed,
      (timer) {
        if (!mounted || !_animationsEnabled) return;

        setState(() {
          if (_isDeleting) {
            _showCursor = true;
            if (_currentDisplayedText.isNotEmpty) {
              _currentDisplayedText = _currentDisplayedText.substring(
                0,
                _currentDisplayedText.length - 1,
              );
            } else {
              _typingTimer?.cancel();
              _isDeleting = false;
              _currentTextIndex = (_currentTextIndex + 1) % widget.texts.length;
              Future.delayed(const Duration(milliseconds: 300), () {
                if (mounted) _startTyping();
              });
            }
          } else {
            _showCursor = true;
            if (_currentDisplayedText.length < fullText.length) {
              _currentDisplayedText = fullText.substring(
                0,
                _currentDisplayedText.length + 1,
              );
              // Sound starts with the first keystroke and stops on the same
              // frame the last character lands, not one tick later.
              _isTypingLine = _currentDisplayedText.length < fullText.length;
            } else {
              _typingTimer?.cancel();
              _isTypingLine = false;
              _isDeleting = true;
              Future.delayed(widget.delayBetweenTexts, () {
                if (mounted) _startTyping();
              });
            }
          }
        });
        _syncTypingSound();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(child: Text(_currentDisplayedText, style: widget.style)),
        // The blink is paint-only, so its own layer stops it from repainting
        // the surrounding surface (e.g. the hero card) twice a second.
        RepaintBoundary(
          child: AnimatedOpacity(
            opacity: _showCursor ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 100),
            child: Text(
              '|',
              style: widget.style.copyWith(
                color: widget.style.color ?? Theme.of(context).primaryColor,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
