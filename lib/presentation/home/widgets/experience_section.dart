import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/models/portfolio/experience.model.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';

/// Lavender used for past-role dates (current role uses the cyan accent).
const _pastAccent = Color(0xFFC4B5FD);

/// Career timeline: a thin vertical rail with collapsible experience cards.
class ExperienceSection extends StatefulWidget {
  final List<ExperienceModel> experiences;

  const ExperienceSection({super.key, required this.experiences});

  @override
  State<ExperienceSection> createState() => _ExperienceSectionState();
}

class _ExperienceSectionState extends State<ExperienceSection>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final experiences = widget.experiences;
    final isMobile = AppScale.isMobile;
    final railGap = isMobile ? 14.0 : 24.0;

    return HomeSectionShell(
      animatedBackground: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionHeader(
            eyebrow: 'Experience',
            title: 'Career Journey',
          ),
          SizedBox(height: isMobile ? 24 : 32),
          Stack(
            children: [
              // Thin timeline rail running alongside the cards.
              Positioned(
                left: 0,
                top: 16,
                bottom: 16,
                width: 2,
                // Same cyan → violet → cyan gradient as the visiting card's
                // top strip, running vertically.
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(2)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.accent,
                        AppColors.primary,
                        AppColors.accent,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: railGap),
                child: Column(
                  children: [
                    for (var i = 0; i < experiences.length; i++) ...[
                      if (i > 0) SizedBox(height: isMobile ? 16 : 24),
                      _ExperienceCard(
                        experience: experiences[i],
                        isCurrent: i == 0,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  final ExperienceModel experience;
  final bool isCurrent;

  const _ExperienceCard({required this.experience, required this.isCurrent});

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  bool _expanded = true;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    // Fetch + decode both clips now so the first hover/tap isn't delayed.
    UiSound.careerHover.preload();
    UiSound.click.preload();
  }

  void _onEnter(PointerEnterEvent event) {
    setState(() => _hovered = true);
    // Real mouse hovers only: touch taps on phones also emit enter events.
    if (event.kind == PointerDeviceKind.mouse) UiSound.careerHover.play();
  }

  void _toggleExpanded() {
    // A deliberate tap on any device, so it plays for touch too.
    UiSound.click.play();
    setState(() => _expanded = !_expanded);
  }

  @override
  Widget build(BuildContext context) {
    final exp = widget.experience;
    final isMobile = AppScale.isMobile;
    final isCurrent = widget.isCurrent;
    final hPad = isMobile ? 18.0 : 26.0;

    final header = GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _toggleExpanded,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, isMobile ? 18 : 24, hPad, 22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          exp.period.toUpperCase(),
                          style: AppTextStyles.mono12.copyWith(
                            color: isCurrent ? AppColors.accent : _pastAccent,
                            fontSize: AppScale.font(10.5),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                        if (exp.isRemote || exp.location.isNotEmpty)
                          _LocationBadge(
                            text: exp.isRemote ? 'Remote' : exp.location,
                            highlighted: exp.isRemote,
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '${exp.role} — ${exp.company}',
                      style: AppTextStyles.sb18.copyWith(
                        fontSize: AppScale.font(isMobile ? 16.5 : 19),
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              AnimatedRotation(
                turns: _expanded ? 0 : 0.5,
                duration: const Duration(milliseconds: 200),
                child: AppFaIcon(
                  AppIcons.solid(FontAwesomeIcons.chevronUp),
                  color: AppColors.textSecondary,
                  size: AppScale.icon(11),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Divider(
          height: 1,
          thickness: 1,
          color: AppColors.border.withValues(alpha: 0.8),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(hPad, 20, hPad, isMobile ? 18 : 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 680),
                child: Text(
                  exp.description,
                  style: AppTextStyles.r14.copyWith(
                    fontSize: AppScale.font(13.5),
                    height: 1.75,
                    color: AppColors.textPrimary.withValues(alpha: 0.75),
                  ),
                ),
              ),
              if (exp.skills.isNotEmpty) ...[
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final skill in exp.skills)
                      _SkillTag(text: skill, highlighted: isCurrent),
                  ],
                ),
              ],
              if (exp.portfolioUrl?.isNotEmpty ?? false) ...[
                const SizedBox(height: 18),
                _PortfolioLink(url: exp.portfolioUrl!),
              ],
            ],
          ),
        ),
      ],
    );

    return MouseRegion(
      onEnter: _onEnter,
      onExit: (_) => setState(() => _hovered = false),
      child: HomeCard(
        highlighted: _hovered,
        highlightColor: isCurrent ? AppColors.accent : AppColors.primary,
        padding: EdgeInsets.zero,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _expanded ? body : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined "View portfolio" button that opens the role's work samples.
class _PortfolioLink extends StatefulWidget {
  final String url;

  const _PortfolioLink({required this.url});

  @override
  State<_PortfolioLink> createState() => _PortfolioLinkState();
}

class _PortfolioLinkState extends State<_PortfolioLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : _pastAccent;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(
          () => Get.find<HomeController>().openExternalLink(widget.url),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: _hovered ? 0.28 : 0.12),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.45),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'View portfolio',
                style: AppTextStyles.r14.copyWith(
                  color: color,
                  fontSize: AppScale.font(12.5),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              AppFaIcon(
                AppIcons.solid(FontAwesomeIcons.arrowUpRightFromSquare),
                color: color,
                size: AppScale.icon(11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pill next to the date: violet for "Remote", outlined grey for a place.
class _LocationBadge extends StatelessWidget {
  final String text;
  final bool highlighted;

  const _LocationBadge({required this.text, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: highlighted
            ? AppColors.primary.withValues(alpha: 0.28)
            : AppColors.textSecondary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: highlighted
              ? AppColors.primary.withValues(alpha: 0.45)
              : AppColors.textSecondary.withValues(alpha: 0.3),
        ),
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.mono12.copyWith(
          color: highlighted
              ? _pastAccent
              : AppColors.textPrimary.withValues(alpha: 0.75),
          fontSize: AppScale.font(9),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// Small mono tech tag; cyan text for the current role, grey otherwise.
class _SkillTag extends StatelessWidget {
  final String text;
  final bool highlighted;

  const _SkillTag({required this.text, required this.highlighted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono12.copyWith(
          color: highlighted
              ? AppColors.accent
              : AppColors.textPrimary.withValues(alpha: 0.8),
          fontSize: AppScale.font(10),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
