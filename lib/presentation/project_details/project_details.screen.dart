import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/data/models/portfolio/project.model.dart';
import 'package:saurav_portfolio/infrastructure/navigation/routes.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/home.screen.dart'
    show PortfolioFooter;
import 'package:saurav_portfolio/presentation/home/widgets/hero_section.dart'
    show FuturisticBackground;
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/presentation/project_details/controllers/project_details.controller.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';
import 'package:saurav_portfolio/widgets/loaders/loading_spinner.dart';
import 'package:saurav_portfolio/widgets/portfolio/fullscreen_screenshot_viewer.dart';
import 'package:saurav_portfolio/widgets/portfolio/project_card.dart'
    show ProjectSquareButton, ProjectStatusPill;

const _lavender = Color(0xFFC4B5FD);
const _barHeight = 64.0;

bool _hasLink(String? url) => url != null && url.isNotEmpty && url != '#';

/// Project detail page: sticky top bar, gridded title band, then screenshots
/// + overview on the left and a bracketed "Project Info" card + key features
/// on the right (stacked on mobile). Uses the same card surfaces, tags and
/// buttons as the home page.
class ProjectDetailsScreen extends GetView<ProjectDetailsController> {
  const ProjectDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    MediaQuery.of(context); // Rebuild on resize for responsive layout.
    // Covers opening a project link directly. A no-op after the first call,
    // so arriving from the home page keeps the same track playing.
    UiSound.bgMusic.startMusic();

    // Opened from a direct link there is no page underneath to go back to, so
    // both the Back button and the browser's back go to the home page.
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Get.offAllNamed(Routes.home);
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldDark,
        body: SafeArea(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: LoadingSpinner());
            }
            if (controller.errorMessage.isNotEmpty) {
              return _MessageState(
                icon: AppIcons.regular(FontAwesomeIcons.circleXmark),
                message: controller.errorMessage.value,
              );
            }
            final project = controller.project.value;
            if (project == null) {
              return _MessageState(
                icon: AppIcons.solid(FontAwesomeIcons.magnifyingGlass),
                message: 'Project not found',
              );
            }
            return _buildContent(context, project);
          }),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context, ProjectModel project) {
    final isDesktop = AppScale.isDesktop;
    final gap = AppScale.isMobile ? 16.0 : 24.0;

    final screenshots = _ScreenshotsSection(project: project);
    final overview = _OverviewCard(project: project, controller: controller);
    final info = _ProjectInfoCard(project: project, controller: controller);
    final features = _FeaturesCard(project: project);

    final body = isDesktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    screenshots,
                    SizedBox(height: gap),
                    overview,
                  ],
                ),
              ),
              const SizedBox(width: 28),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    info,
                    if (project.features.isNotEmpty) ...[
                      SizedBox(height: gap),
                      features,
                    ],
                  ],
                ),
              ),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              screenshots,
              SizedBox(height: gap),
              info,
              SizedBox(height: gap),
              overview,
              if (project.features.isNotEmpty) ...[
                SizedBox(height: gap),
                features,
              ],
            ],
          );

    return Stack(
      children: [
        Positioned.fill(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: _barHeight),
                _TitleBand(project: project),
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppScale.pagePaddingHorizontal(),
                    vertical: AppScale.sectionPaddingVertical() * 1.2,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: AppScale.contentMaxWidth(),
                      ),
                      child: body,
                    ),
                  ),
                ),
                const PortfolioFooter(),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: _TopBar(project: project, controller: controller),
        ),
      ],
    );
  }
}

// ─────────────────────────────── Top bar ───────────────────────────────

class _TopBar extends StatelessWidget {
  final ProjectModel project;
  final ProjectDetailsController controller;

  const _TopBar({required this.project, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isPubDev =
        _hasLink(project.liveUrl) && project.liveUrl!.contains('pub.dev');

    final actions = <Widget>[
      if (_hasLink(project.playStoreUrl))
        ProjectSquareButton(
          size: 34,
          icon: AppIcons.googlePlay,
          tooltip: 'Get on Google Play',
          onTap: () => controller.openExternalLink(project.playStoreUrl),
        ),
      if (_hasLink(project.appStoreUrl))
        ProjectSquareButton(
          size: 34,
          icon: AppIcons.ios,
          tooltip: 'Get on App Store',
          onTap: () => controller.openExternalLink(project.appStoreUrl),
        ),
      if (project.showCode && _hasLink(project.githubUrl))
        ProjectSquareButton(
          size: 34,
          icon: AppIcons.github,
          tooltip: 'View source code',
          onTap: () => controller.openExternalLink(project.githubUrl),
        ),
      if (_hasLink(project.liveUrl))
        ProjectSquareButton(
          size: 34,
          icon: AppIcons.solid(FontAwesomeIcons.arrowUpRightFromSquare),
          tooltip: isPubDev ? 'View on pub.dev' : 'Launch live demo',
          onTap: () => controller.openExternalLink(project.liveUrl),
        ),
    ];

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          height: _barHeight,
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
                  const _BackPill(),
                  Expanded(
                    child: AppScale.isMobile
                        ? const SizedBox.shrink()
                        : Text(
                            'PROJECT DETAIL // ${project.title.toUpperCase()}',
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.mono12.copyWith(
                              color: AppColors.accent,
                              fontSize: AppScale.font(10),
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1,
                            ),
                          ),
                  ),
                  for (var i = 0; i < actions.length; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    actions[i],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BackPill extends StatefulWidget {
  const _BackPill();

  @override
  State<_BackPill> createState() => _BackPillState();
}

class _BackPillState extends State<_BackPill> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : AppColors.textSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(() => Navigator.maybePop(context)),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.cardDark : AppColors.surfaceDark,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFaIcon(
                AppIcons.solid(FontAwesomeIcons.arrowLeft),
                color: color,
                size: AppScale.icon(11),
              ),
              const SizedBox(width: 8),
              Text(
                'Back',
                style: AppTextStyles.r12.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                  fontSize: AppScale.font(12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ────────────────────────────── Title band ──────────────────────────────

class _TitleBand extends StatelessWidget {
  final ProjectModel project;

  const _TitleBand({required this.project});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final isPubDev =
        _hasLink(project.liveUrl) && project.liveUrl!.contains('pub.dev');

    final parts = project.title.trim().split(' ');
    final last = parts.length > 1 ? parts.removeLast() : '';
    final first = parts.join(' ');
    final titleStyle = AppTextStyles.b48.copyWith(
      fontSize: AppScale.font(isMobile ? 30 : 40),
      color: const Color(0xFFE5E7EB),
      fontWeight: FontWeight.w700,
      letterSpacing: -1,
      height: 1.1,
    );

    return FuturisticBackground(
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: AppColors.border.withValues(alpha: 0.8)),
          ),
        ),
        padding: EdgeInsets.symmetric(
          horizontal: AppScale.pagePaddingHorizontal(),
          vertical: isMobile ? 28 : 40,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: AppScale.contentMaxWidth()),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _AppIconBox(project: project, size: isMobile ? 44 : 54),
                SizedBox(width: isMobile ? 14 : 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 14,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Wrap(
                            crossAxisAlignment: WrapCrossAlignment.end,
                            children: [
                              Text(
                                last.isEmpty ? first : '$first ',
                                style: titleStyle,
                              ),
                              if (last.isNotEmpty)
                                ShaderMask(
                                  blendMode: BlendMode.srcIn,
                                  shaderCallback: (bounds) =>
                                      const LinearGradient(
                                        colors: [
                                          Color(0xFF38BDF8),
                                          AppColors.primaryLight,
                                        ],
                                      ).createShader(bounds),
                                  child: Text(last, style: titleStyle),
                                ),
                            ],
                          ),
                          ProjectStatusPill(
                            project: project,
                            isPubDev: isPubDev,
                            large: true,
                          ),
                        ],
                      ),
                      if ((project.subtitle ?? '').isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          project.subtitle!,
                          style: AppTextStyles.r14.copyWith(
                            fontSize: AppScale.font(isMobile ? 13 : 14.5),
                            color: AppColors.textPrimary.withValues(
                              alpha: 0.78,
                            ),
                          ),
                        ),
                      ],
                    ],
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

class _AppIconBox extends StatelessWidget {
  final ProjectModel project;
  final double size;

  const _AppIconBox({required this.project, required this.size});

  @override
  Widget build(BuildContext context) {
    final image = project.imageUrl;
    Widget content;
    if (image == null) {
      content = Center(
        child: AppFaIcon(
          AppIcons.projects,
          color: AppColors.accent,
          size: size * 0.4,
        ),
      );
    } else if (image.endsWith('.svg')) {
      content = Padding(
        padding: EdgeInsets.all(size * 0.18),
        child: SvgPicture.asset(image, fit: BoxFit.contain),
      );
    } else {
      content = Image.asset(image, fit: BoxFit.cover);
    }

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.surfaceDark,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: content,
    );
  }
}

// ────────────────────────────── Screenshots ─────────────────────────────

class _ScreenshotsSection extends StatelessWidget {
  final ProjectModel project;

  const _ScreenshotsSection({required this.project});

  @override
  Widget build(BuildContext context) {
    if (project.screenshots.isEmpty) return const SizedBox.shrink();

    final isDesktopShots =
        project.tags.any((t) {
          final tag = t.toLowerCase();
          return tag.contains('web') ||
              tag.contains('admin') ||
              tag.contains('cms') ||
              tag.contains('desktop');
        }) ||
        project.title.toLowerCase().contains('cms');

    final isMobile = AppScale.isMobile;
    final galleryHeight = isDesktopShots
        ? (isMobile ? 200.0 : 250.0)
        : (isMobile ? 380.0 : 460.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Project Screenshots',
                style: AppTextStyles.sb18.copyWith(
                  fontSize: AppScale.font(isMobile ? 17 : 19),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            _CountPill(
              label:
                  '${project.screenshots.length} '
                  '${project.screenshots.length == 1 ? 'SHOT' : 'SHOTS'}',
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: galleryHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            // Keep the strip inside its column so it can't slide under the
            // Project Info card.
            clipBehavior: Clip.hardEdge,
            itemCount: project.screenshots.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: UiSound.click.withSound(
                  () => FullScreenScreenshotViewer.show(
                    context: context,
                    screenshots: project.screenshots,
                    initialIndex: index,
                  ),
                ),
                child: _DeviceMockup(
                  assetPath: project.screenshots[index],
                  isDesktop: isDesktopShots,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _CountPill extends StatelessWidget {
  final String label;

  const _CountPill({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: AppTextStyles.mono12.copyWith(
          color: _lavender,
          fontSize: AppScale.font(9),
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

// ─────────────────────────────── Overview ───────────────────────────────

class _OverviewCard extends StatelessWidget {
  final ProjectModel project;
  final ProjectDetailsController controller;

  const _OverviewCard({required this.project, required this.controller});

  /// Breaks a long description into two readable paragraphs.
  List<String> _paragraphs(String text) {
    final explicit = text
        .split('\n\n')
        .map((p) => p.trim())
        .where((p) => p.isNotEmpty)
        .toList();
    if (explicit.length > 1 || text.length < 320) return explicit;

    // Split at the sentence break closest to the middle of the text.
    final sentenceEnds = RegExp(r'\. (?=[A-Z])').allMatches(text).toList();
    if (sentenceEnds.isEmpty) return explicit;
    final middle = text.length / 2;
    final best = sentenceEnds.reduce(
      (a, b) => (a.start - middle).abs() <= (b.start - middle).abs() ? a : b,
    );
    return [
      text.substring(0, best.start + 1).trim(),
      text.substring(best.end).trim(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final paragraphs = _paragraphs(project.description);
    final repoUrl = project.showCode && _hasLink(project.githubUrl)
        ? project.githubUrl
        : null;

    return HomeCard(
      padding: EdgeInsets.all(isMobile ? 18 : 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const HomeEyebrow('// Project overview', color: AppColors.accent),
          const SizedBox(height: 8),
          Text(
            'About the Project',
            style: AppTextStyles.sb18.copyWith(
              fontSize: AppScale.font(isMobile ? 19 : 22),
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < paragraphs.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Text(
              paragraphs[i],
              style: AppTextStyles.r14.copyWith(
                fontSize: AppScale.font(isMobile ? 13.5 : 14),
                height: 1.75,
                color: AppColors.textPrimary.withValues(alpha: 0.78),
              ),
            ),
          ],
          if (repoUrl != null) ...[
            const SizedBox(height: 20),
            Divider(height: 1, color: AppColors.border.withValues(alpha: 0.8)),
            const SizedBox(height: 18),
            const HomeEyebrow('Checkout code'),
            const SizedBox(height: 10),
            _RepoLink(
              url: repoUrl,
              onTap: () => controller.openExternalLink(repoUrl),
            ),
          ],
        ],
      ),
    );
  }
}

class _RepoLink extends StatefulWidget {
  final String url;
  final VoidCallback onTap;

  const _RepoLink({required this.url, required this.onTap});

  @override
  State<_RepoLink> createState() => _RepoLinkState();
}

class _RepoLinkState extends State<_RepoLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(widget.onTap),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.cardDark,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              AppFaIcon(
                AppIcons.github,
                color: AppColors.textPrimary,
                size: AppScale.icon(15),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  widget.url,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.mono12.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.9),
                    fontSize: AppScale.font(11.5),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              AppFaIcon(
                AppIcons.solid(FontAwesomeIcons.arrowUpRightFromSquare),
                color: AppColors.textSecondary,
                size: AppScale.icon(11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────────────────────── Project info ─────────────────────────────

class _ProjectInfoCard extends StatelessWidget {
  final ProjectModel project;
  final ProjectDetailsController controller;

  const _ProjectInfoCard({required this.project, required this.controller});

  String get _specLabel {
    final kind = (project.subtitle ?? '').split('·').first.trim().toLowerCase();
    if (kind.contains('mobile')) return 'MOBILE';
    if (kind.contains('package')) return 'PACKAGE';
    if (kind.contains('web')) return 'WEB';
    return 'APP';
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final isPubDev =
        _hasLink(project.liveUrl) && project.liveUrl!.contains('pub.dev');
    final hasPlay = _hasLink(project.playStoreUrl);
    final hasApp = _hasLink(project.appStoreUrl);
    final hasLive = _hasLink(project.liveUrl);

    return CustomPaint(
      foregroundPainter: const _BracketPainter(),
      child: Padding(
        padding: const EdgeInsets.all(_BracketPainter.inset),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surfaceDark.withValues(alpha: 0.6),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: AppColors.border),
          ),
          child: Stack(
            children: [
              Padding(
                padding: EdgeInsets.all(isMobile ? 18 : 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Project Info',
                            style: AppTextStyles.sb18.copyWith(
                              fontSize: AppScale.font(isMobile ? 17 : 19),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        Text(
                          'SYS.SPEC // $_specLabel',
                          style: AppTextStyles.mono12.copyWith(
                            color: AppColors.accent,
                            fontSize: AppScale.font(9.5),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Divider(
                      height: 1,
                      color: AppColors.border.withValues(alpha: 0.8),
                    ),
                    const SizedBox(height: 18),
                    const HomeEyebrow(
                      'Technologies used',
                      color: AppColors.accent,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [for (final tag in project.tags) HomeTag(tag)],
                    ),
                    if (hasLive || hasPlay || hasApp) ...[
                      const SizedBox(height: 22),
                      if (hasLive)
                        _ActionButton(
                          primary: true,
                          caption: isPubDev
                              ? 'PUBLISHED PACKAGE'
                              : 'LIVE WEB APP',
                          label: isPubDev
                              ? 'View on pub.dev'
                              : 'Launch Live Demo',
                          icon: isPubDev
                              ? AppIcons.solid(FontAwesomeIcons.cube)
                              : AppIcons.solid(FontAwesomeIcons.rocket),
                          onTap: () =>
                              controller.openExternalLink(project.liveUrl),
                        ),
                      if (hasPlay) ...[
                        if (hasLive) const SizedBox(height: 10),
                        _ActionButton(
                          primary: !hasLive,
                          caption: 'ANDROID',
                          label: 'Get it on Google Play',
                          icon: AppIcons.googlePlay,
                          onTap: () =>
                              controller.openExternalLink(project.playStoreUrl),
                        ),
                      ],
                      if (hasApp) ...[
                        if (hasLive || hasPlay) const SizedBox(height: 10),
                        _ActionButton(
                          caption: 'IOS',
                          label: 'Download on the App Store',
                          icon: AppIcons.ios,
                          onTap: () =>
                              controller.openExternalLink(project.appStoreUrl),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
              // Gradient strip along the top edge (same as the visiting card).
              const Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 3,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accent,
                        AppColors.primary,
                        AppColors.accent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full-width action: gradient (primary) or outlined, with a small caption
/// above the label and an external-link icon on the right.
class _ActionButton extends StatefulWidget {
  final String caption;
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool primary;

  const _ActionButton({
    required this.caption,
    required this.label,
    required this.icon,
    required this.onTap,
    this.primary = false,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final primary = widget.primary;
    final fg = primary ? Colors.white : AppColors.textPrimary;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() {
        _hovered = false;
        _pressed = false;
      }),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: UiSound.click.withSound(widget.onTap),
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              gradient: primary
                  ? LinearGradient(
                      colors: [
                        AppColors.primary,
                        _hovered
                            ? const Color(0xFF0E8FA6)
                            : const Color(0xFF0F766E),
                      ],
                    )
                  : null,
              color: primary
                  ? null
                  : (_hovered ? AppColors.cardDark : AppColors.surfaceDark),
              borderRadius: BorderRadius.circular(6),
              border: primary
                  ? null
                  : Border.all(
                      color: _hovered
                          ? AppColors.primaryLight.withValues(alpha: 0.5)
                          : AppColors.border,
                    ),
              boxShadow: primary && _hovered
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              children: [
                AppFaIcon(widget.icon, color: fg, size: AppScale.icon(15)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.caption,
                        style: AppTextStyles.mono12.copyWith(
                          color: fg.withValues(alpha: 0.75),
                          fontSize: AppScale.font(8.5),
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.label,
                        style: AppTextStyles.r14.copyWith(
                          color: fg,
                          fontWeight: FontWeight.w600,
                          fontSize: AppScale.font(14),
                        ),
                      ),
                    ],
                  ),
                ),
                AppFaIcon(
                  AppIcons.solid(FontAwesomeIcons.arrowUpRightFromSquare),
                  color: fg.withValues(alpha: 0.85),
                  size: AppScale.icon(12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Cyan → violet L-brackets just outside a card's corners.
class _BracketPainter extends CustomPainter {
  static const double inset = 7;

  const _BracketPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.accent, AppColors.primary],
      ).createShader(rect);
    const len = 16.0;
    final w = size.width;
    final h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(0, len)
        ..lineTo(0, 0)
        ..lineTo(len, 0)
        ..moveTo(w - len, 0)
        ..lineTo(w, 0)
        ..lineTo(w, len)
        ..moveTo(w, h - len)
        ..lineTo(w, h)
        ..lineTo(w - len, h)
        ..moveTo(len, h)
        ..lineTo(0, h)
        ..lineTo(0, h - len),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BracketPainter oldDelegate) => false;
}

// ───────────────────────────── Key features ─────────────────────────────

class _FeaturesCard extends StatelessWidget {
  final ProjectModel project;

  const _FeaturesCard({required this.project});

  static final _icons = [
    AppIcons.solid(FontAwesomeIcons.bolt),
    AppIcons.solid(FontAwesomeIcons.chartLine),
    AppIcons.solid(FontAwesomeIcons.layerGroup),
    AppIcons.solid(FontAwesomeIcons.shieldHalved),
    AppIcons.solid(FontAwesomeIcons.wandMagicSparkles),
    AppIcons.solid(FontAwesomeIcons.gaugeHigh),
    AppIcons.solid(FontAwesomeIcons.puzzlePiece),
    AppIcons.solid(FontAwesomeIcons.mobileScreen),
  ];

  /// Splits "🎯 Title: description" into (title, description), dropping any
  /// leading emoji so the icon box carries the visual instead.
  (String, String) _parse(String feature) {
    var text = feature.trim();
    final runes = text.runes.toList();
    if (runes.isNotEmpty && runes.first > 0x2000) {
      text = String.fromCharCodes(runes.skip(1)).trim();
      if (text.runes.isNotEmpty && text.runes.first == 0xFE0F) {
        text = String.fromCharCodes(text.runes.skip(1)).trim();
      }
    }
    final colon = text.indexOf(':');
    if (colon == -1) return (text, '');
    return (text.substring(0, colon).trim(), text.substring(colon + 1).trim());
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    return HomeCard(
      padding: EdgeInsets.all(isMobile ? 18 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Key Features',
            style: AppTextStyles.sb18.copyWith(
              fontSize: AppScale.font(isMobile ? 17 : 19),
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          for (var i = 0; i < project.features.length; i++) ...[
            if (i > 0) const SizedBox(height: 18),
            _FeatureRow(
              icon: _icons[i % _icons.length],
              parsed: _parse(project.features[i]),
            ),
          ],
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final (String, String) parsed;

  const _FeatureRow({required this.icon, required this.parsed});

  @override
  Widget build(BuildContext context) {
    final (title, desc) = parsed;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: AppScale.icon(36),
          height: AppScale.icon(36),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.22),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Center(
            child: AppFaIcon(
              icon,
              color: AppColors.primaryLight,
              size: AppScale.icon(13),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.sb18.copyWith(
                  fontSize: AppScale.font(15),
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (desc.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  desc,
                  style: AppTextStyles.r14.copyWith(
                    fontSize: AppScale.font(13),
                    height: 1.6,
                    color: AppColors.textPrimary.withValues(alpha: 0.72),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────── Error / empty ─────────────────────────────

class _MessageState extends StatelessWidget {
  final IconData icon;
  final String message;

  const _MessageState({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppFaIcon(icon, color: AppColors.textSecondary, size: 44),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTextStyles.sb18.copyWith(fontSize: AppScale.font(17)),
            ),
            const SizedBox(height: 20),
            ProjectSquareButton(
              size: 40,
              icon: AppIcons.solid(FontAwesomeIcons.house),
              tooltip: 'Back to home',
              onTap: () => Get.offAllNamed('/'),
            ),
          ],
        ),
      ),
    );
  }
}

class _DeviceMockup extends StatefulWidget {
  final String assetPath;
  final bool isDesktop;

  const _DeviceMockup({required this.assetPath, this.isDesktop = false});

  @override
  State<_DeviceMockup> createState() => _DeviceMockupState();
}

class _DeviceMockupState extends State<_DeviceMockup> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isDesktop) {
      return _buildDesktopMockup();
    }
    return _buildPhoneMockup();
  }

  Widget _buildDesktopMockup() {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _isHovered ? -6.0 : 0.0, 0.0),
        child: AspectRatio(
          aspectRatio: 16 / 10,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF353849),
                  Color(0xFF20222D),
                  Color(0xFF14151D),
                  Color(0xFF2B2D3C),
                ],
                stops: [0.0, 0.3, 0.7, 1.0],
              ),
              border: Border.all(
                color: _isHovered
                    ? AppColors.accent.withValues(alpha: 0.6)
                    : const Color(0xFF3A3D50),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.55),
                  blurRadius: _isHovered ? 24 : 16,
                  spreadRadius: _isHovered ? 2 : 0,
                  offset: Offset(0, _isHovered ? 12 : 8),
                ),
                if (_isHovered)
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.25),
                    blurRadius: 28,
                    spreadRadius: 1,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: Column(
              children: [
                // macOS Style Window Header Bar
                Container(
                  height: AppScale.h(28),
                  padding: EdgeInsets.symmetric(horizontal: AppScale.w(12)),
                  decoration: const BoxDecoration(
                    color: Color(0xFF171922),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFF5F56),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Color(0xFFFFBD2E),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: Color(0xFF27C93F),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.08),
                            width: 0.8,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: AppScale.icon(10),
                              color: AppColors.accent.withValues(alpha: 0.9),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'admin.mentora.app',
                              style: AppTextStyles.mono12.copyWith(
                                color: AppColors.textSecondary,
                                fontSize: AppScale.font(9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
                // Screenshot Viewport
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(12),
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.asset(
                          widget.assetPath,
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.medium,
                        ),
                        if (_isHovered)
                          Positioned(
                            bottom: AppScale.h(12),
                            right: AppScale.w(12),
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 150),
                              opacity: _isHovered ? 1.0 : 0.0,
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: AppScale.w(10),
                                  vertical: AppScale.h(4),
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.75),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: AppColors.accent.withValues(
                                      alpha: 0.4,
                                    ),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.4,
                                      ),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.zoom_in,
                                      color: AppColors.accent,
                                      size: AppScale.icon(12),
                                    ),
                                    SizedBox(width: AppScale.w(4)),
                                    Text(
                                      'View Full',
                                      style: AppTextStyles.mono12.copyWith(
                                        color: Colors.white,
                                        fontSize: AppScale.font(10),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneMockup() {
    final double bezelWidth = AppScale.w(5.5);
    final double outerRadius = AppScale.r(26);
    final double innerRadius = AppScale.r(20);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0.0, _isHovered ? -6.0 : 0.0, 0.0),
        child: AspectRatio(
          aspectRatio: 9 / 19.5,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Hardware Buttons on left side (Volume up, Volume down, Action button)
              Positioned(
                left: -2.5,
                top: AppScale.h(60),
                child: Container(
                  width: 3.5,
                  height: AppScale.h(22),
                  decoration: const BoxDecoration(
                    color: Color(0xFF383A4A),
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(2),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -2.5,
                top: AppScale.h(90),
                child: Container(
                  width: 3.5,
                  height: AppScale.h(38),
                  decoration: const BoxDecoration(
                    color: Color(0xFF383A4A),
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(2),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: -2.5,
                top: AppScale.h(134),
                child: Container(
                  width: 3.5,
                  height: AppScale.h(38),
                  decoration: const BoxDecoration(
                    color: Color(0xFF383A4A),
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(2),
                    ),
                  ),
                ),
              ),
              // Hardware Button on right side (Power button)
              Positioned(
                right: -2.5,
                top: AppScale.h(85),
                child: Container(
                  width: 3.5,
                  height: AppScale.h(50),
                  decoration: const BoxDecoration(
                    color: Color(0xFF383A4A),
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(2),
                    ),
                  ),
                ),
              ),

              // Main Phone Body Container
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(outerRadius),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF424558), // Titanium highlight rim
                      Color(0xFF20222D),
                      Color(0xFF14151D),
                      Color(0xFF353849),
                    ],
                    stops: [0.0, 0.3, 0.7, 1.0],
                  ),
                  border: Border.all(
                    color: _isHovered
                        ? AppColors.accent.withValues(alpha: 0.6)
                        : const Color(0xFF3A3D50),
                    width: 1.5,
                  ),
                  boxShadow: [
                    // Deep ambient shadow
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.55),
                      blurRadius: _isHovered ? 24 : 16,
                      spreadRadius: _isHovered ? 2 : 0,
                      offset: Offset(0, _isHovered ? 12 : 8),
                    ),
                    // Accent neon glow when hovered
                    if (_isHovered)
                      BoxShadow(
                        color: AppColors.accent.withValues(alpha: 0.25),
                        blurRadius: 28,
                        spreadRadius: 1,
                        offset: const Offset(0, 6),
                      ),
                  ],
                ),
                child: Container(
                  margin: EdgeInsets.all(bezelWidth),
                  decoration: BoxDecoration(
                    color: const Color(0xFF07080B), // Black inner bezel
                    borderRadius: BorderRadius.circular(innerRadius),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(innerRadius - 1),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        // 1. Screenshot Image perfectly filled
                        Image.asset(
                          widget.assetPath,
                          fit: BoxFit.fill,
                          filterQuality: FilterQuality.medium,
                        ),

                        // 2. Speaker Grill Slit (very top of bezel)
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: AppScale.h(3.5)),
                            child: Container(
                              width: AppScale.w(36),
                              height: AppScale.h(2.5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1B1C24),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),

                        // 3. Realistic Dynamic Island Notch
                        Align(
                          alignment: Alignment.topCenter,
                          child: Padding(
                            padding: EdgeInsets.only(top: AppScale.h(8)),
                            child: Container(
                              width: AppScale.w(58),
                              height: AppScale.h(14),
                              decoration: BoxDecoration(
                                color: Colors.black,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.6),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  // Camera lens reflection dot
                                  Container(
                                    width: AppScale.w(6),
                                    height: AppScale.h(6),
                                    margin: EdgeInsets.only(
                                      right: AppScale.w(6),
                                    ),
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Color(0xFF1E293B),
                                          Color(0xFF0F172A),
                                          Colors.black,
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // 4. Diagonal Glass Reflection Sheen
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.07),
                                    Colors.white.withValues(alpha: 0.02),
                                    Colors.transparent,
                                    Colors.white.withValues(alpha: 0.015),
                                  ],
                                  stops: const [0.0, 0.25, 0.5, 1.0],
                                ),
                              ),
                            ),
                          ),
                        ),

                        // 5. iOS Home Indicator Bar at Bottom
                        Align(
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: EdgeInsets.only(bottom: AppScale.h(6)),
                            child: Container(
                              width: AppScale.w(44),
                              height: AppScale.h(3.5),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.4),
                                borderRadius: BorderRadius.circular(3),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.3),
                                    blurRadius: 2,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                        // 6. Subtle Hover Zoom Badge
                        if (_isHovered)
                          Positioned(
                            bottom: AppScale.h(16),
                            left: 0,
                            right: 0,
                            child: Center(
                              child: AnimatedOpacity(
                                duration: const Duration(milliseconds: 150),
                                opacity: _isHovered ? 1.0 : 0.0,
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: AppScale.w(10),
                                    vertical: AppScale.h(4),
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.75),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.accent.withValues(
                                        alpha: 0.4,
                                      ),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.4,
                                        ),
                                        blurRadius: 8,
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.zoom_in,
                                        color: AppColors.accent,
                                        size: AppScale.icon(12),
                                      ),
                                      SizedBox(width: AppScale.w(4)),
                                      Text(
                                        'View Full',
                                        style: AppTextStyles.mono12.copyWith(
                                          color: Colors.white,
                                          fontSize: AppScale.font(10),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
