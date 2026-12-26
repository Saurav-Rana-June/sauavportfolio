import 'package:flutter/material.dart';
import 'package:saurav_portfolio/data/methods/app_method.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';

/// Floats the sound controls over [child] on every page: a sound on/off button
/// in the bottom right corner, or, while the browser is blocking audio, a
/// small "Tap for sound" pill in its place.
/// Browsers keep every page silent until the visitor's first
/// click, tap or key press, so this asks for it. Any gesture anywhere on the
/// page starts the sound and removes the pill.
class SoundControls extends StatelessWidget {
  const SoundControls({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottom = 24 + MediaQuery.paddingOf(context).bottom;
    final side = AppScale.isMobile ? 16.0 : 24.0;
    return Stack(
      children: [
        Positioned.fill(child: child),
        Positioned(
          left: 0,
          right: 0,
          bottom: bottom,
          child: Center(
            child: ValueListenableBuilder<bool>(
              valueListenable: UiSound.blocked,
              builder: (_, blocked, __) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: blocked ? const _Pill() : const SizedBox.shrink(),
              ),
            ),
          ),
        ),
        Positioned(
          right: side + MediaQuery.paddingOf(context).right,
          bottom: bottom,
          child: ValueListenableBuilder<bool>(
            valueListenable: UiSound.blocked,
            builder: (_, blocked, __) => AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: blocked ? const SizedBox.shrink() : const _ToggleButton(),
            ),
          ),
        ),
      ],
    );
  }
}

/// Switches all sound on or off and remembers the choice for the next visit.
class _ToggleButton extends StatelessWidget {
  const _ToggleButton();

  void _toggle() {
    final enable = !UiSound.enabled.value;
    UiSound.setEnabled(enable);
    AppMethod.setSoundEnabled(enable);
    if (enable) UiSound.click.play(); // Confirms that sound is back.
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: UiSound.enabled,
      builder: (_, enabled, __) => Semantics(
        button: true,
        label: enabled ? 'Turn sound off' : 'Turn sound on',
        child: Material(
          color: AppColors.cardDark,
          shape: CircleBorder(
            side: BorderSide(
              color: enabled
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.border,
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            mouseCursor: SystemMouseCursors.click,
            onTap: _toggle,
            child: SizedBox.square(
              dimension: 48,
              child: Icon(
                enabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                size: 22,
                color: enabled
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill();

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Semantics(
        button: true,
        child: GestureDetector(
          // The page-wide gesture listener starts the sound; this only stops
          // the tap from also reaching whatever is underneath.
          onTap: () {},
          child: Material(
            color: AppColors.cardDark,
            shape: StadiumBorder(
              side: BorderSide(color: AppColors.primary.withValues(alpha: 0.5)),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.volume_up_rounded,
                    size: 16,
                    color: AppColors.textPrimary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Tap for sound',
                    style: AppTextStyles.r14.copyWith(
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
