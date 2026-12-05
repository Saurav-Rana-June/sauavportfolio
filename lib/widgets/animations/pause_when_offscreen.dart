import 'package:flutter/widgets.dart';

/// Tells a widget when it scrolls into or out of view, so it can pause
/// looping animations (or sounds) nobody can see.
///
/// Listens to every ancestor [Scrollable] rather than one specific
/// controller, so it works on any screen (the home page, the project details
/// page) and through nested scroll views. [onVisibilityChanged] only fires
/// when visibility actually flips, not on every scroll tick. Tickers are
/// still muted by [TickerMode] for hidden routes and hidden card faces.
mixin PauseWhenOffscreen<T extends StatefulWidget> on State<T> {
  final List<ScrollPosition> _scrollPositions = [];
  bool? _isOnscreen;

  /// Whether the widget was on screen at the last check; false until the
  /// first check runs after the first frame.
  bool get isOnscreen => _isOnscreen ?? false;

  void onVisibilityChanged(bool visible);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Re-runs when a Scrollable swaps its position (e.g. a physics change).
    _detachScrollPositions();
    var scrollable = Scrollable.maybeOf(context);
    while (scrollable != null) {
      final position = scrollable.position;
      position.addListener(_checkVisibility);
      _scrollPositions.add(position);
      scrollable = Scrollable.maybeOf(scrollable.context);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisibility());
  }

  @override
  void dispose() {
    _detachScrollPositions();
    super.dispose();
  }

  void _detachScrollPositions() {
    for (final position in _scrollPositions) {
      position.removeListener(_checkVisibility);
    }
    _scrollPositions.clear();
  }

  void _checkVisibility() {
    if (!mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return;

    final top = box.localToGlobal(Offset.zero).dy;
    final visible =
        top < MediaQuery.sizeOf(context).height && top + box.size.height > 0;
    if (visible == _isOnscreen) return;
    _isOnscreen = visible;
    onVisibilityChanged(visible);
  }
}
