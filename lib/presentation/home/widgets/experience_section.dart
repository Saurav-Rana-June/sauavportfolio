import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:saurav_portfolio/data/models/portfolio/experience.model.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';

/// Career timeline: a vertical accent rail with collapsible experience cards.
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

    return HomeSectionShell(
      animatedBackground: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeSectionHeader(
            eyebrow: 'Experience',
            title: 'Career Journey',
          ),
          SizedBox(height: AppScale.isMobile ? 24 : 32),
          Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        AppColors.accent,
                        AppColors.primary.withValues(alpha: 0.6),
                        AppColors.border,
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: AppScale.isMobile ? 12 : 16),
                child: Column(
                  children: [
                    for (var i = 0; i < experiences.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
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
  Widget build(BuildContext context) {
    final exp = widget.experience;
    final isMobile = AppScale.isMobile;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: HomeCard(
        highlighted: _hovered,
        highlightColor: widget.isCurrent ? AppColors.accent : AppColors.primary,
        padding: EdgeInsets.all(isMobile ? 16 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _expanded = !_expanded),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                  color: AppColors.accent,
                                  fontSize: AppScale.font(9.5),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                              _LocationBadge(
                                text: exp.isRemote ? 'Remote' : exp.location,
                                filled: exp.isRemote,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${exp.role} — ${exp.company}',
                            style: AppTextStyles.sb18.copyWith(
                              fontSize: AppScale.font(isMobile ? 15 : 16.5),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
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
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 14),
                        Text(
                          exp.description,
                          style: AppTextStyles.r12.copyWith(
                            fontSize: AppScale.font(12.5),
                            height: 1.7,
                          ),
                        ),
                        if (exp.skills.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: exp.skills.map(HomeTag.new).toList(),
                          ),
                        ],
                      ],
                    )
                  : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocationBadge extends StatelessWidget {
  final String text;
  final bool filled;

  const _LocationBadge({required this.text, required this.filled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: filled
            ? AppColors.primary.withValues(alpha: 0.85)
            : AppColors.border.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        text.toUpperCase(),
        style: AppTextStyles.mono12.copyWith(
          color: filled ? Colors.white : AppColors.textSecondary,
          fontSize: AppScale.font(8.5),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
