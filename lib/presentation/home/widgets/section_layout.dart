import 'package:flutter/material.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/widgets/hero_section.dart'
    show FuturisticBackground;

/// Full-bleed band that hosts one home section: hairline top divider,
/// optional tinted background, and a centered max-width content column.
class HomeSectionShell extends StatelessWidget {
  final Widget child;
  final bool tinted;

  /// Paints the hero's animated grid / glow-orb backdrop behind the section.
  final bool animatedBackground;

  const HomeSectionShell({
    super.key,
    required this.child,
    this.tinted = false,
    this.animatedBackground = false,
  });

  @override
  Widget build(BuildContext context) {
    final band = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tinted
            ? AppColors.surfaceDark.withValues(alpha: 0.45)
            : Colors.transparent,
        border: Border(
          top: BorderSide(
            color: AppColors.border.withValues(alpha: 0.7),
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: AppScale.pagePaddingHorizontal(),
        vertical: AppScale.sectionPaddingVertical() * 1.4,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: AppScale.contentMaxWidth()),
          child: child,
        ),
      ),
    );

    return animatedBackground ? FuturisticBackground(child: band) : band;
  }
}

/// Left-aligned eyebrow + title, with an optional subtitle pinned to the
/// right edge on wider screens (stacked underneath on mobile).
class HomeSectionHeader extends StatelessWidget {
  final String eyebrow;
  final String title;
  final String? subtitle;

  const HomeSectionHeader({
    super.key,
    required this.eyebrow,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final titleBlock = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        HomeEyebrow(eyebrow),
        const SizedBox(height: 8),
        Text(
          title,
          style: AppTextStyles.b32.copyWith(
            fontSize: AppScale.font(AppScale.isMobile ? 26 : 30),
            fontWeight: FontWeight.w700,
            letterSpacing: -0.6,
          ),
        ),
      ],
    );

    final subtitleText = subtitle == null
        ? null
        : Text(
            subtitle!,
            textAlign: AppScale.isMobile ? TextAlign.start : TextAlign.end,
            style: AppTextStyles.r14.copyWith(fontSize: AppScale.font(13)),
          );

    if (AppScale.isMobile || subtitleText == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          titleBlock,
          if (subtitleText != null) ...[
            const SizedBox(height: 8),
            subtitleText,
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: titleBlock),
        const SizedBox(width: 24),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: subtitleText,
          ),
        ),
      ],
    );
  }
}

/// Small monospaced uppercase label used above section titles.
class HomeEyebrow extends StatelessWidget {
  final String text;
  final Color? color;

  const HomeEyebrow(this.text, {super.key, this.color});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.mono12.copyWith(
        color: color ?? AppColors.textSecondary,
        letterSpacing: 1.6,
        fontWeight: FontWeight.w700,
        fontSize: AppScale.font(10),
      ),
    );
  }
}

/// Pill-shaped filter tab with a trailing count, shared by Skills & Projects.
class HomeFilterChip extends StatefulWidget {
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const HomeFilterChip({
    super.key,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  State<HomeFilterChip> createState() => _HomeFilterChipState();
}

class _HomeFilterChipState extends State<HomeFilterChip> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final selected = widget.selected;
    final isMobile = AppScale.isMobile;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(widget.onTap),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 10 : 12,
            vertical: isMobile ? 5 : 6,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.22)
                : AppColors.surfaceDark.withValues(alpha: _hovered ? 0.9 : 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected
                  ? AppColors.primary.withValues(alpha: 0.7)
                  : AppColors.border.withValues(alpha: _hovered ? 1 : 0.8),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.label,
                style: AppTextStyles.r12.copyWith(
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  fontSize: AppScale.font(isMobile ? 10.5 : 11),
                  letterSpacing: 0.1,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${widget.count}',
                style: AppTextStyles.mono12.copyWith(
                  color: selected
                      ? AppColors.primaryLight
                      : AppColors.textSecondary.withValues(alpha: 0.6),
                  fontSize: AppScale.font(isMobile ? 9 : 9.5),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Flat bordered card surface used by the redesigned sections.
class HomeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final bool highlighted;
  final Color highlightColor;

  const HomeCard({
    super.key,
    required this.child,
    this.padding,
    this.highlighted = false,
    this.highlightColor = AppColors.primary,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: padding ?? EdgeInsets.all(AppScale.isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.cardDark
            : AppColors.surfaceDark.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: highlighted
              ? highlightColor.withValues(alpha: 0.45)
              : AppColors.border,
        ),
      ),
      child: child,
    );
  }
}

/// Tiny monospaced tag chip (tech stack labels).
class HomeTag extends StatelessWidget {
  final String text;

  const HomeTag(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.scaffoldDark.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono12.copyWith(
          fontSize: AppScale.font(9.5),
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
