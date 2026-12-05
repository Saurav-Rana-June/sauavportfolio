import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';
import 'package:saurav_portfolio/widgets/layout/portfolio_nav_section.dart';

/// Full-width top bar: brand on the left, section links in a pill rail in the
/// middle, and a "Review CV" action on the right. Collapses to a menu sheet
/// below desktop width.
class PortfolioNavbar extends StatelessWidget {
  const PortfolioNavbar({
    super.key,
    required this.activeSection,
    required this.onLogoTap,
    required this.onSectionTap,
    required this.onCvTap,
  });

  final PortfolioNavSection activeSection;
  final VoidCallback onLogoTap;
  final ValueChanged<PortfolioNavSection> onSectionTap;
  final VoidCallback onCvTap;

  static const double desktopHeight = 64;
  static const double compactHeight = 58;

  static double get height =>
      AppScale.isDesktop ? desktopHeight : compactHeight;

  static final _items = [
    _NavItem(PortfolioNavSection.about, 'About', AppIcons.about),
    _NavItem(PortfolioNavSection.experience, 'Experience', AppIcons.work),
    _NavItem(PortfolioNavSection.skills, 'Stack', AppIcons.code),
    _NavItem(PortfolioNavSection.projects, 'Projects', AppIcons.projects),
    _NavItem(PortfolioNavSection.contact, 'Contact', AppIcons.contact),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = AppScale.isDesktop;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(
            horizontal: AppScale.pagePaddingHorizontal(),
          ),
          decoration: BoxDecoration(
            color: AppColors.scaffoldDark.withValues(alpha: 0.82),
            border: Border(
              bottom: BorderSide(
                color: AppColors.border.withValues(alpha: 0.8),
              ),
            ),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: AppScale.contentMaxWidth()),
              child: Row(
                children: [
                  _BrandLockup(onTap: onLogoTap),
                  const Spacer(),
                  if (isDesktop) ...[
                    _DesktopNavRail(
                      activeSection: activeSection,
                      items: _items,
                      onTap: onSectionTap,
                    ),
                    const Spacer(),
                    _CvButton(onTap: onCvTap),
                  ] else ...[
                    _CvButton(onTap: onCvTap, compact: AppScale.isMobile),
                    const SizedBox(width: 8),
                    _MenuButton(onTap: () => _openMenu(context)),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openMenu(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) => _MobileMenuSheet(
        items: _items,
        activeSection: activeSection,
        onTap: (section) {
          Navigator.pop(sheetContext);
          onSectionTap(section);
        },
        onCvTap: () {
          Navigator.pop(sheetContext);
          onCvTap();
        },
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.section, this.label, this.icon);

  final PortfolioNavSection section;
  final String label;
  final IconData icon;
}

class _BrandLockup extends StatefulWidget {
  const _BrandLockup({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_BrandLockup> createState() => _BrandLockupState();
}

class _BrandLockupState extends State<_BrandLockup> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final logoSize = AppScale.isMobile ? 30.0 : 34.0;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(widget.onTap),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: logoSize,
              height: logoSize,
              padding: EdgeInsets.all(logoSize * 0.2),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: _hovered
                      ? AppColors.accent.withValues(alpha: 0.7)
                      : AppColors.primary.withValues(alpha: 0.55),
                ),
              ),
              child: SvgPicture.asset(
                'assets/images/logo.svg',
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Saurav Rana',
                  style: AppTextStyles.sb18.copyWith(
                    fontSize: AppScale.font(14),
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'Flutter Engineer',
                  style: AppTextStyles.mono12.copyWith(
                    color: AppColors.accent,
                    fontSize: AppScale.font(9.5),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DesktopNavRail extends StatelessWidget {
  const _DesktopNavRail({
    required this.activeSection,
    required this.items,
    required this.onTap,
  });

  final PortfolioNavSection activeSection;
  final List<_NavItem> items;
  final ValueChanged<PortfolioNavSection> onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in items)
            _NavLink(
              label: item.label,
              isActive: activeSection == item.section,
              onTap: () => onTap(item.section),
            ),
        ],
      ),
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.isActive;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(widget.onTap),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: active
                ? AppColors.primary.withValues(alpha: 0.2)
                : _hovered
                ? AppColors.cardDark
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : Colors.transparent,
            ),
          ),
          child: Text(
            widget.label,
            style: AppTextStyles.r12.copyWith(
              color: active || _hovered
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              fontSize: AppScale.font(11.5),
            ),
          ),
        ),
      ),
    );
  }
}

class _CvButton extends StatefulWidget {
  const _CvButton({required this.onTap, this.compact = false});

  final VoidCallback onTap;
  final bool compact;

  @override
  State<_CvButton> createState() => _CvButtonState();
}

class _CvButtonState extends State<_CvButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : AppColors.textSecondary;
    return Tooltip(
      message: 'Download CV',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: UiSound.click.withSound(widget.onTap),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: EdgeInsets.symmetric(
              horizontal: widget.compact ? 10 : 12,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              color: _hovered ? AppColors.cardDark : Colors.transparent,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(
                color: _hovered
                    ? AppColors.primary.withValues(alpha: 0.6)
                    : AppColors.border,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppFaIcon(
                  AppIcons.resume,
                  color: color,
                  size: AppScale.icon(12),
                ),
                if (!widget.compact) ...[
                  const SizedBox(width: 8),
                  Text(
                    'Review CV',
                    style: AppTextStyles.r12.copyWith(
                      color: color,
                      fontWeight: FontWeight.w500,
                      fontSize: AppScale.font(11.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceDark,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(4),
        side: const BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: UiSound.click.withSound(onTap),
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: AppFaIcon(
            AppIcons.menu,
            color: AppColors.textPrimary,
            size: AppScale.icon(16),
          ),
        ),
      ),
    );
  }
}

class _MobileMenuSheet extends StatelessWidget {
  const _MobileMenuSheet({
    required this.items,
    required this.activeSection,
    required this.onTap,
    required this.onCvTap,
  });

  final List<_NavItem> items;
  final PortfolioNavSection activeSection;
  final ValueChanged<PortfolioNavSection> onTap;
  final VoidCallback onCvTap;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          decoration: const BoxDecoration(
            color: AppColors.glassFill,
            border: Border(top: BorderSide(color: AppColors.glassBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 10),
                  child: Text(
                    'NAVIGATION',
                    style: AppTextStyles.mono12.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: AppScale.font(10),
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
                for (final item in items)
                  _SheetRow(
                    icon: item.icon,
                    label: item.label,
                    isActive: activeSection == item.section,
                    onTap: () => onTap(item.section),
                  ),
                const SizedBox(height: 6),
                _SheetRow(
                  icon: AppIcons.resume,
                  label: 'Review CV',
                  isActive: false,
                  onTap: onCvTap,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Material(
        color: isActive
            ? AppColors.primary.withValues(alpha: 0.16)
            : AppColors.surfaceDark.withValues(alpha: 0.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
          side: BorderSide(
            color: isActive
                ? AppColors.primary.withValues(alpha: 0.5)
                : AppColors.border,
          ),
        ),
        child: InkWell(
          onTap: UiSound.click.withSound(onTap),
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                AppFaIcon(
                  icon,
                  size: AppScale.icon(15),
                  color: isActive ? AppColors.accent : AppColors.textSecondary,
                ),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: AppTextStyles.r14.copyWith(
                    color: isActive
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
