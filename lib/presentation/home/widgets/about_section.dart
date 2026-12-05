import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';

/// About section: bio + location on the left, focus-area cards on the right.
class AboutSection extends StatefulWidget {
  final ProfileModel? profile;

  const AboutSection({super.key, required this.profile});

  @override
  State<AboutSection> createState() => _AboutSectionState();
}

class _AboutSectionState extends State<AboutSection>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final bio = widget.profile?.bio ?? '';
    final location = widget.profile?.location ?? '';
    final isDesktop = AppScale.isDesktop;

    final left = _AboutBio(bio: bio, location: location);
    const right = _FocusCards();

    return HomeSectionShell(
      tinted: true,
      child: isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 9,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const HomeSectionHeader(
                        eyebrow: 'About me',
                        title: 'Who I Am',
                      ),
                      const SizedBox(height: 20),
                      left,
                    ],
                  ),
                ),
                const SizedBox(width: 40),
                const Expanded(flex: 11, child: right),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const HomeSectionHeader(eyebrow: 'About me', title: 'Who I Am'),
                const SizedBox(height: 20),
                left,
                const SizedBox(height: 28),
                right,
              ],
            ),
    );
  }
}

class _AboutBio extends StatelessWidget {
  final String bio;
  final String location;

  const _AboutBio({required this.bio, required this.location});

  @override
  Widget build(BuildContext context) {
    final paragraphs = bio
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();

    // Same size/colour as the hero bio paragraph.
    final bodyStyle = AppTextStyles.r14.copyWith(
      fontSize: AppScale.font(AppScale.isMobile ? 13.5 : 14.5),
      height: 1.75,
      color: AppColors.textPrimary.withValues(alpha: 0.78),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < paragraphs.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          Text(paragraphs[i], style: bodyStyle),
        ],
        if (location.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              AppFaIcon(
                AppIcons.location,
                color: AppColors.accent,
                size: AppScale.icon(14),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  location,
                  // Matches the contact-card values.
                  style: AppTextStyles.r14.copyWith(
                    fontSize: AppScale.font(13.5),
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FocusCards extends StatelessWidget {
  const _FocusCards();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _AboutFocusCard(
          icon: AppIcons.mobile,
          title: 'Cross-Platform Development',
          description:
              'Building native-quality mobile apps for both iOS and Android from a unified Flutter and Dart codebase.',
        ),
        const SizedBox(height: 12),
        _AboutFocusCard(
          icon: AppIcons.projects,
          title: 'Clean Architecture',
          description:
              'Applying SOLID principles and modular Clean Architecture layers for scalable, maintainable production codebases.',
        ),
        const SizedBox(height: 12),
        _AboutFocusCard(
          icon: AppIcons.bolt,
          title: 'Performance Focused',
          description:
              'Optimizing frame rendering, state management, and responsive adaptive layouts across mobile and web viewports.',
        ),
      ],
    );
  }
}

class _AboutFocusCard extends StatefulWidget {
  final IconData icon;
  final String title;
  final String description;

  const _AboutFocusCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  State<_AboutFocusCard> createState() => _AboutFocusCardState();
}

class _AboutFocusCardState extends State<_AboutFocusCard> {
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    // Fetch + decode the clip now so the first hover isn't delayed.
    UiSound.cardHover.preload();
  }

  void _onEnter(PointerEnterEvent event) {
    setState(() => _isHovered = true);
    // Real mouse hovers only: touch taps on phones also emit enter events.
    if (event.kind == PointerDeviceKind.mouse) UiSound.cardHover.play();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: _onEnter,
      onExit: (_) => setState(() => _isHovered = false),
      child: HomeCard(
        highlighted: _isHovered,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: AppScale.icon(38),
              height: AppScale.icon(38),
              decoration: BoxDecoration(
                color: AppColors.scaffoldDark,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: _isHovered
                      ? AppColors.primary.withValues(alpha: 0.5)
                      : AppColors.border,
                ),
              ),
              child: Center(
                child: AppFaIcon(
                  widget.icon,
                  color: _isHovered
                      ? AppColors.primaryLight
                      : AppColors.textSecondary,
                  size: AppScale.icon(15),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.title,
                    // Same as project-card titles.
                    style: AppTextStyles.sb18.copyWith(
                      fontSize: AppScale.font(AppScale.isMobile ? 16 : 17),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  // Same as Career Journey card descriptions.
                  Text(
                    widget.description,
                    style: AppTextStyles.r14.copyWith(
                      fontSize: AppScale.font(13.5),
                      height: 1.7,
                      color: AppColors.textPrimary.withValues(alpha: 0.75),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
