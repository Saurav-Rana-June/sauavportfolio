import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/models/portfolio/project.model.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';

const _cardBody = Color(0xFF0B0C11);

/// Project card: banner image with a status pill, then title + "type ·
/// domain" subtitle with square link buttons, a two-line description, and a
/// tag footer separated by a hairline.
class ProjectCard extends StatefulWidget {
  final ProjectModel project;
  final VoidCallback onTap;

  const ProjectCard({super.key, required this.project, required this.onTap});

  @override
  State<ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<ProjectCard> {
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    // Fetch + decode both clips now so the first hover/click isn't delayed.
    UiSound.careerHover.preload();
    UiSound.projectSelect.preload();
  }

  void _onEnter(PointerEnterEvent event) {
    setState(() => _hovered = true);
    // Real mouse hovers only: touch taps on phones also emit enter events.
    if (event.kind == PointerDeviceKind.mouse) UiSound.careerHover.play();
  }

  void _select() {
    UiSound.projectSelect.play();
    widget.onTap();
  }

  bool _has(String? url) => url != null && url.isNotEmpty && url != '#';

  @override
  Widget build(BuildContext context) {
    final project = widget.project;
    final homeController = Get.find<HomeController>();
    final isMobile = AppScale.isMobile;
    final pad = isMobile ? 16.0 : 18.0;

    final isPubDev =
        _has(project.liveUrl) && project.liveUrl!.contains('pub.dev');
    final hasPlayStore = _has(project.playStoreUrl);
    final hasAppStore = _has(project.appStoreUrl);

    final links = <Widget>[
      if (hasPlayStore)
        ProjectSquareButton(
          icon: AppIcons.googlePlay,
          tooltip: 'Get on Play Store',
          onTap: () => homeController.openExternalLink(project.playStoreUrl),
        ),
      if (hasAppStore)
        ProjectSquareButton(
          icon: AppIcons.ios,
          tooltip: 'Get on App Store',
          onTap: () => homeController.openExternalLink(project.appStoreUrl),
        ),
      if (project.showCode && _has(project.githubUrl))
        ProjectSquareButton(
          icon: AppIcons.github,
          tooltip: 'View GitHub Repository',
          onTap: () => homeController.openExternalLink(project.githubUrl),
        ),
      ProjectSquareButton(
        icon: AppIcons.solid(FontAwesomeIcons.arrowRight),
        rotateUp: true,
        tooltip: isPubDev ? 'View on pub.dev' : 'View project',
        highlighted: _hovered,
        // _select plays the project select sound instead of the click.
        clickSound: false,
        onTap: _select,
      ),
    ];

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: _onEnter,
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: _select,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _hovered
                  ? AppColors.accent.withValues(alpha: 0.45)
                  : AppColors.border,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Banner
              AspectRatio(
                aspectRatio: 2.05,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    AnimatedScale(
                      scale: _hovered ? 1.04 : 1,
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOutCubic,
                      child: _buildBanner(project),
                    ),
                    Positioned(
                      top: 10,
                      left: 10,
                      child: ProjectStatusPill(
                        project: project,
                        isPubDev: isPubDev,
                      ),
                    ),
                  ],
                ),
              ),

              // Title, subtitle, links, description
              Padding(
                padding: EdgeInsets.fromLTRB(pad, pad, pad, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                project.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.sb18.copyWith(
                                  fontSize: AppScale.font(isMobile ? 16 : 17),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if ((project.subtitle ?? '').isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  project.subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTextStyles.mono12.copyWith(
                                    fontSize: AppScale.font(9.5),
                                    color: AppColors.textSecondary.withValues(
                                      alpha: 0.85,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (var i = 0; i < links.length; i++) ...[
                              if (i > 0) const SizedBox(width: 6),
                              links[i],
                            ],
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      project.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.r14.copyWith(
                        fontSize: AppScale.font(12.5),
                        height: 1.65,
                        color: AppColors.textPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),

              // Tag footer
              if (project.tags.isNotEmpty) ...[
                Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.border.withValues(alpha: 0.8),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(pad, 12, pad, 14),
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final tag in project.tags.take(4)) _TagChip(tag),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBanner(ProjectModel project) {
    final banner = project.bannerAsset;
    if (banner != null && !banner.endsWith('.svg')) {
      return Image.asset(
        banner,
        fit: BoxFit.cover,
        width: double.infinity,
        errorBuilder: (_, __, ___) => const _PlaceholderBanner(),
      );
    }
    if (project.title.toLowerCase().contains('scenariokit')) {
      return const _PackageBanner();
    }
    if (banner != null) {
      return Container(
        color: AppColors.surfaceDark,
        alignment: Alignment.center,
        child: SvgPicture.asset(banner, width: 70, height: 70),
      );
    }
    return const _PlaceholderBanner();
  }
}

/// Dark rounded pill over the banner: LIVE ON STORE / IN DEVELOPMENT / etc.
/// Shared by the project card and the project details header.
class ProjectStatusPill extends StatelessWidget {
  final ProjectModel project;
  final bool isPubDev;

  /// Larger, more descriptive variant used in the details header.
  final bool large;

  const ProjectStatusPill({
    super.key,
    required this.project,
    required this.isPubDev,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    final isLive =
        (project.playStoreUrl != null && project.playStoreUrl != '#') ||
        (project.appStoreUrl != null && project.appStoreUrl != '#');

    final (String label, Color color, IconData icon) = project.isInDevelopment
        ? (
            large ? 'CURRENTLY IN DEVELOPMENT' : 'IN DEVELOPMENT',
            AppColors.accent,
            AppIcons.regular(FontAwesomeIcons.clock),
          )
        : isPubDev
        ? (
            'PUB.DEV PACKAGE',
            AppColors.accent,
            AppIcons.solid(FontAwesomeIcons.cube),
          )
        : isLive
        ? (
            'LIVE ON STORE',
            AppColors.success,
            AppIcons.regular(FontAwesomeIcons.circleCheck),
          )
        : (
            'LIVE ON WEB',
            AppColors.success,
            AppIcons.regular(FontAwesomeIcons.circleCheck),
          );

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 8,
        vertical: large ? 5 : 4,
      ),
      decoration: BoxDecoration(
        color: _cardBody.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (large) ...[
            AppFaIcon(icon, color: color, size: AppScale.icon(10)),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: AppTextStyles.mono12.copyWith(
              color: color,
              fontSize: AppScale.font(large ? 9.5 : 8.5),
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// 30px outlined square icon button (links + the "open" arrow).
class ProjectSquareButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool rotateUp;
  final bool highlighted;
  final double size;

  /// Plays the shared button click. Off for callers whose [onTap] already
  /// plays its own sound (the project card's "open" arrow).
  final bool clickSound;

  const ProjectSquareButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.rotateUp = false,
    this.highlighted = false,
    this.size = 30,
    this.clickSound = true,
  });

  @override
  State<ProjectSquareButton> createState() => _ProjectSquareButtonState();
}

class _ProjectSquareButtonState extends State<ProjectSquareButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final active = _hovered || widget.highlighted;
    Widget icon = AppFaIcon(
      widget.icon,
      color: active ? AppColors.textPrimary : AppColors.textSecondary,
      size: AppScale.icon(widget.size * 0.38),
    );
    if (widget.rotateUp) {
      // Turn → into ↗ for the "open" affordance.
      icon = Transform.rotate(angle: -0.785, child: icon);
    }

    return Tooltip(
      message: widget.tooltip,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: widget.clickSound
              ? UiSound.click.withSound(widget.onTap)
              : widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: active ? AppColors.cardDark : AppColors.surfaceDark,
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                color: active
                    ? AppColors.accent.withValues(alpha: 0.5)
                    : AppColors.border,
              ),
            ),
            child: Center(child: icon),
          ),
        ),
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String text;

  const _TagChip(this.text);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(3),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        text,
        style: AppTextStyles.mono12.copyWith(
          fontSize: AppScale.font(9.5),
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary.withValues(alpha: 0.8),
        ),
      ),
    );
  }
}

/// Neutral banner used when a project has no image.
class _PlaceholderBanner extends StatelessWidget {
  const _PlaceholderBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceDark,
      alignment: Alignment.center,
      child: AppFaIcon(
        AppIcons.regular(FontAwesomeIcons.image),
        color: AppColors.textSecondary.withValues(alpha: 0.4),
        size: 44,
      ),
    );
  }
}

/// Generated banner for the ScenarioKit package (no artwork asset).
class _PackageBanner extends StatelessWidget {
  const _PackageBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.surfaceDark,
            const Color(0xFF131522),
            AppColors.accent.withValues(alpha: 0.12),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppFaIcon(
            AppIcons.solid(FontAwesomeIcons.cubes),
            color: AppColors.accent,
            size: 26,
          ),
          const SizedBox(height: 8),
          Text(
            'ScenarioKit Flutter',
            style: AppTextStyles.sb18.copyWith(
              fontSize: AppScale.font(15),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
