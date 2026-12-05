import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/widgets/animations/animated_typing_text.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';
import 'package:saurav_portfolio/widgets/layout/portfolio_nav_section.dart';

const _cardBody = Color(0xFF0B0C11);
const _cardStrip = Color(0xFF14151C);

/// Landing view rendered as an interactive "visiting card".
///
/// Front: developer credential (intro, CTAs, stats). Back: the animated
/// [FuturisticIllustration] "signature". The card starts on the back while the
/// page-load logo flight docks into the illustration, then flips to the front.
class HeroSection extends StatefulWidget {
  final ProfileModel? profile;

  const HeroSection({super.key, required this.profile});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection>
    with AutomaticKeepAliveClientMixin, SingleTickerProviderStateMixin {
  late final HomeController _controller;
  late final AnimationController _flip;
  Worker? _dockWorker;
  int _replay = 0;
  bool _userInteracted = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<HomeController>();
    _flip = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 750),
    );

    if (!_controller.isHeroLogoDocked.value) {
      // Show the signature side so the loader's logo can land in it.
      _flip.value = 1;
      _dockWorker = ever<bool>(_controller.isHeroLogoDocked, (docked) {
        if (docked) _scheduleAutoFlip();
      });
    }
  }

  void _scheduleAutoFlip() {
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (!mounted || _userInteracted || _flip.value < 1) return;
      _flip.animateTo(0, curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _dockWorker?.dispose();
    _flip.dispose();
    super.dispose();
  }

  void _toggleFlip() {
    _userInteracted = true;
    if (_flip.value < 0.5) {
      setState(() => _replay++);
      _flip.animateTo(1, curve: Curves.easeInOutCubic);
    } else {
      _flip.animateTo(0, curve: Curves.easeInOutCubic);
    }
  }

  void _replaySignature() {
    _userInteracted = true;
    setState(() => _replay++);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final profile = widget.profile;

    final front = _FrontFace(
      profile: profile,
      controller: _controller,
      onFlip: _toggleFlip,
    );
    final back = _BackFace(
      profile: profile,
      replay: _replay,
      onReplay: _replaySignature,
      onFlip: _toggleFlip,
    );

    final card = AnimatedBuilder(
      animation: _flip,
      builder: (context, _) {
        final v = _flip.value;
        final showBack = v >= 0.5;

        // The tree shape stays the same for every flip value. Returning
        // differently nested widgets at rest, mid-flip and past the halfway
        // point used to unmount and re-inflate both faces three times per
        // flip. At rest the identity matrix takes RenderTransform's
        // translation-only fast path, so it costs nothing. Past halfway the
        // extra half turn keeps the back face readable (same result as the
        // old nested rotationY(pi) about the same center).
        final transform = (v == 0 || v == 1)
            ? Matrix4.identity()
            : (Matrix4.identity()
                ..setEntry(3, 2, 0.0011)
                ..rotateY(v * math.pi + (showBack ? math.pi : 0)));

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          // Mid-flip only the matrix changes, so the faces' recorded layer is
          // reused every frame instead of repainting the whole card.
          child: RepaintBoundary(
            child: Stack(
              children: [
                // Front always sizes the card so both faces share one height.
                Visibility(
                  visible: !showBack,
                  maintainSize: true,
                  maintainAnimation: true,
                  maintainState: true,
                  // maintainSize requires maintainAnimation, so pause the
                  // front face's tickers here while the back is shown.
                  child: TickerMode(enabled: !showBack, child: front),
                ),
                Positioned.fill(
                  child: Visibility(
                    visible: showBack,
                    maintainState: true,
                    child: back,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    return FuturisticBackground(
      child: Container(
        width: double.infinity,
        // Same horizontal padding/max-width as HomeSectionShell, widened by the
        // bracket inset so the card's edges line up with the other sections
        // and only the corner brackets sit in the gutter.
        padding: EdgeInsets.fromLTRB(
          AppScale.pagePaddingHorizontal() - _FramePainter.inset,
          AppScale.heroPaddingVertical() * 0.55,
          AppScale.pagePaddingHorizontal() - _FramePainter.inset,
          AppScale.heroPaddingVertical() * 0.8,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppScale.contentMaxWidth() + _FramePainter.inset * 2,
            ),
            child: Column(
              children: [
                CustomPaint(
                  foregroundPainter: const _FramePainter(),
                  child: Padding(
                    padding: const EdgeInsets.all(_FramePainter.inset),
                    child: card,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AppFaIcon(
                      AppIcons.solid(FontAwesomeIcons.handPointer),
                      color: AppColors.accent,
                      size: AppScale.icon(11),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'INTERACTIVE VISITING CARD — FLIP TO REVEAL ANIMATED SIGNATURE',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.mono12.copyWith(
                          fontSize: AppScale.font(9.5),
                          letterSpacing: 0.8,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Rounded card surface with a thin gradient strip along the top edge.
class _CardShell extends StatelessWidget {
  final List<Color> stripColors;
  final Widget child;

  const _CardShell({required this.stripColors, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _cardBody,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.45),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
          // Minimal violet → cyan glow bleeding out from the card's sides.
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.14),
            blurRadius: 70,
            spreadRadius: -6,
            offset: const Offset(-28, -8),
          ),
          BoxShadow(
            color: AppColors.accent.withValues(alpha: 0.11),
            blurRadius: 70,
            spreadRadius: -6,
            offset: const Offset(28, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          child,
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: stripColors),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lighter header/footer band inside the card.
class _CardStrip extends StatelessWidget {
  final Widget child;
  final bool top;

  const _CardStrip({required this.child, this.top = true});

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final divider = BorderSide(color: AppColors.border.withValues(alpha: 0.7));
    return Container(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        top ? (isMobile ? 14 : 16) : 14,
        isMobile ? 16 : 28,
        14,
      ),
      decoration: BoxDecoration(
        color: _cardStrip,
        border: top ? Border(bottom: divider) : Border(top: divider),
      ),
      child: child,
    );
  }
}

// ───────────────────────────── Front face ─────────────────────────────

class _FrontFace extends StatelessWidget {
  final ProfileModel? profile;
  final HomeController controller;
  final VoidCallback onFlip;

  const _FrontFace({
    required this.profile,
    required this.controller,
    required this.onFlip,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final intro = _CredentialIntro(profile: profile, controller: controller);
    final panel = _CredentialPanel(profile: profile, controller: controller);

    return _CardShell(
      stripColors: const [
        AppColors.accent,
        AppColors.primary,
        AppColors.accent,
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardStrip(
            child: Row(
              children: [
                Expanded(
                  child: Obx(() {
                    final company = controller.experiences.isNotEmpty
                        ? controller.experiences.first.company
                        : 'EkoDemy';
                    return _AvailableBadge(label: 'Working @ $company');
                  }),
                ),
                const SizedBox(width: 12),
                _CardActionButton(
                  icon: AppIcons.solid(FontAwesomeIcons.rotate),
                  label: isMobile ? 'Flip' : 'Flip to signature',
                  color: AppColors.accent,
                  onTap: onFlip,
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 18 : 28,
              vertical: isMobile ? 26 : (AppScale.isTablet ? 40 : 52),
            ),
            child: AppScale.isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 11, child: intro),
                      const SizedBox(width: 36),
                      Expanded(flex: 8, child: panel),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [intro, const SizedBox(height: 24), panel],
                  ),
          ),
        ],
      ),
    );
  }
}

class _AvailableBadge extends StatelessWidget {
  final String label;

  const _AvailableBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: AppColors.success.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.success.withValues(alpha: 0.35)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PulsingStatusDot(color: AppColors.success),
            const SizedBox(width: 7),
            Flexible(
              child: Text(
                label.toUpperCase(),
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.mono12.copyWith(
                  color: AppColors.success,
                  fontSize: AppScale.font(9.5),
                  letterSpacing: 0.8,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CredentialIntro extends StatelessWidget {
  final ProfileModel? profile;
  final HomeController controller;

  const _CredentialIntro({required this.profile, required this.controller});

  @override
  Widget build(BuildContext context) {
    final name = (profile?.name ?? 'Saurav Rana').trim();
    final title = profile?.title ?? '';
    final parts = name.split(' ');
    final lastName = parts.length > 1 ? parts.removeLast() : '';
    final firstName = parts.join(' ');
    final isMobile = AppScale.isMobile;

    final nameStyle = AppTextStyles.b48.copyWith(
      fontSize: isMobile ? 40.0 : (AppScale.isTablet ? 50.0 : 56.0),
      color: const Color(0xFFE5E7EB),
      fontWeight: FontWeight.w700,
      letterSpacing: -1.6,
      height: 1.05,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '// DEVELOPER CREDENTIAL',
          style: AppTextStyles.mono12.copyWith(
            color: AppColors.accent,
            fontSize: AppScale.font(10.5),
            letterSpacing: 1.2,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            Text(
              lastName.isEmpty ? firstName : '$firstName ',
              style: nameStyle,
            ),
            if (lastName.isNotEmpty)
              ShaderMask(
                blendMode: BlendMode.srcIn,
                shaderCallback: (bounds) => const LinearGradient(
                  colors: [Color(0xFF38BDF8), AppColors.primaryLight],
                ).createShader(bounds),
                child: Text(lastName, style: nameStyle),
              ),
          ],
        ),
        const SizedBox(height: 10),
        AnimatedTypingText(
          texts: [
            title.isNotEmpty ? title : 'Senior Flutter Developer',
            'UI/UX & Figma Enthusiast',
            'FastAPI Learner',
            'Cross-Platform Apps Developer',
          ],
          style: AppTextStyles.sb18.copyWith(
            color: const Color(0xFFC4B5FD),
            fontWeight: FontWeight.w600,
            fontSize: AppScale.font(isMobile ? 18 : 21),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Passionate Flutter Engineer with 2.5+ years of experience building '
          'high-performance cross-platform apps. Skilled in Flutter, '
          'Figma-to-Flutter development, Clean Architecture, and expanding '
          'into FastAPI backends.',
          style: AppTextStyles.r14.copyWith(
            height: 1.7,
            fontSize: AppScale.font(isMobile ? 13.5 : 14.5),
            color: AppColors.textPrimary.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: AppScale.isMobile ? 8 : 12,
          runSpacing: 12,
          children: [
            _CardCtaButton(
              primary: true,
              label: 'View Projects',
              icon: AppIcons.regular(FontAwesomeIcons.briefcase),
              onPressed: () => controller.scrollToSection(
                controller.projectsSectionKey,
                PortfolioNavSection.projects,
              ),
            ),
            _CardCtaButton(
              label: 'Contact Me',
              icon: AppIcons.regular(FontAwesomeIcons.envelope),
              onPressed: () => controller.scrollToSection(
                controller.contactSectionKey,
                PortfolioNavSection.contact,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        _SocialRow(profile: profile, controller: controller),
      ],
    );
  }
}

class _SocialRow extends StatelessWidget {
  final ProfileModel? profile;
  final HomeController controller;

  const _SocialRow({required this.profile, required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = profile;
    if (p == null) return const SizedBox.shrink();
    bool has(String? url) => url != null && url.isNotEmpty && url != '#';

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Text(
            'FIND ME ON //',
            style: AppTextStyles.mono12.copyWith(
              color: AppColors.textPrimary.withValues(alpha: 0.7),
              letterSpacing: 1.2,
              fontWeight: FontWeight.w700,
              fontSize: AppScale.font(9.5),
            ),
          ),
        ),
        if (has(p.githubUrl))
          _SocialIconButton(
            icon: AppIcons.github,
            label: 'GITHUB',
            onPressed: () => controller.openExternalLink(p.githubUrl),
          ),
        if (has(p.linkedInUrl))
          _SocialIconButton(
            icon: AppIcons.linkedin,
            label: 'LINKEDIN',
            onPressed: () => controller.openExternalLink(p.linkedInUrl),
          ),
        _SocialIconButton(
          icon: AppIcons.mail,
          label: 'EMAIL',
          onPressed: () => controller.openExternalLink('mailto:${p.email}'),
        ),
      ],
    );
  }
}

/// Right-hand credential block: specialty header, stats and key facts.
class _CredentialPanel extends StatelessWidget {
  final ProfileModel? profile;
  final HomeController controller;

  const _CredentialPanel({required this.profile, required this.controller});

  @override
  Widget build(BuildContext context) {
    final location = profile?.location ?? 'Rishikesh, Uttarakhand, India';
    final city = location.split(',').first.trim();
    final email = profile?.email ?? '';

    return Container(
      padding: EdgeInsets.all(AppScale.isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: _cardStrip,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.accent.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.5),
                  ),
                ),
                child: Center(
                  child: AppFaIcon(
                    AppIcons.projects,
                    color: AppColors.accent,
                    size: AppScale.icon(15),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Cross-Platform Craft',
                      style: AppTextStyles.sb18.copyWith(
                        fontSize: AppScale.font(14.5),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'IOS · ANDROID · WEB',
                      style: AppTextStyles.mono12.copyWith(
                        color: AppColors.accent,
                        fontSize: AppScale.font(9),
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.textSecondary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(3),
                ),
                child: Text(
                  'VERIFIED',
                  style: AppTextStyles.mono12.copyWith(
                    color: AppColors.textPrimary.withValues(alpha: 0.75),
                    fontSize: AppScale.font(8.5),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Row(
            children: [
              Expanded(
                child: _StatTile(value: '2.5+', label: 'YEARS'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _StatTile(value: '15+', label: 'PROJECTS'),
              ),
              SizedBox(width: 8),
              Expanded(
                child: _StatTile(value: '25K+', label: 'USERS'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _ReadoutRow(label: 'Location', value: '$city, IN'),
          if (email.isNotEmpty)
            _ReadoutRow(
              label: 'Email',
              value: email,
              valueColor: AppColors.accent,
              onTap: () => controller.openExternalLink('mailto:$email'),
            ),
          const _ReadoutRow(
            label: 'Core Stack',
            value: 'Flutter · Dart · GetX · BLoC',
          ),
          const _ReadoutRow(
            label: 'Expanding Into',
            value: 'FASTAPI BACKEND',
            highlight: true,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Back face ─────────────────────────────

class _BackFace extends StatelessWidget {
  final ProfileModel? profile;
  final int replay;
  final VoidCallback onReplay;
  final VoidCallback onFlip;

  const _BackFace({
    required this.profile,
    required this.replay,
    required this.onReplay,
    required this.onFlip,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final email = profile?.email ?? '';
    final location = profile?.location ?? 'Rishikesh, Uttarakhand, India';

    final title = Text(
      'VERIFIED SIGNATURE // SR-${DateTime.now().year}',
      style: AppTextStyles.mono12.copyWith(
        color: const Color(0xFFC4B5FD),
        fontSize: AppScale.font(10.5),
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
      ),
    );
    final actions = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CardActionButton(
          icon: AppIcons.solid(FontAwesomeIcons.signature),
          label: isMobile ? 'Replay' : 'Replay signature',
          onTap: onReplay,
        ),
        const SizedBox(width: 8),
        _CardActionButton(
          icon: AppIcons.solid(FontAwesomeIcons.rotate),
          label: isMobile ? 'Flip' : 'Flip to front',
          color: AppColors.accent,
          onTap: onFlip,
        ),
      ],
    );

    final footerStyle = AppTextStyles.r12.copyWith(
      fontSize: AppScale.font(11.5),
      color: AppColors.textPrimary.withValues(alpha: 0.85),
    );

    return _CardShell(
      stripColors: const [AppColors.primary, AppColors.accent],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardStrip(
            child: isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [title, const SizedBox(height: 10), actions],
                  )
                : Row(
                    children: [
                      Expanded(child: title),
                      actions,
                    ],
                  ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Narrow phones: smaller signature with a quote underneath,
                // so the tall back face isn't mostly empty space.
                final narrow = MediaQuery.sizeOf(context).width < 400;
                final fit =
                    math.min(constraints.maxWidth, constraints.maxHeight) - 24;
                final size = narrow
                    ? math.min(constraints.maxWidth - 56, 230.0)
                    : fit.clamp(140.0, 340.0);
                Widget signature = FuturisticIllustration(size: size);
                if (replay > 0) {
                  signature = TweenAnimationBuilder<double>(
                    key: ValueKey(replay),
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1300),
                    curve: const Interval(0.3, 1, curve: Curves.easeOutBack),
                    builder: (context, t, child) => Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: Transform.rotate(
                        angle: (1 - t) * -0.9,
                        child: Transform.scale(
                          scale: 0.55 + 0.45 * t,
                          child: child,
                        ),
                      ),
                    ),
                    child: signature,
                  );
                }
                if (!narrow) return Center(child: signature);
                return Center(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        signature,
                        const SizedBox(height: 28),
                        const _LearningQuote(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          _CardStrip(
            top: false,
            child: Wrap(
              spacing: 20,
              runSpacing: 8,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    if (email.isNotEmpty)
                      _IconText(
                        icon: AppIcons.mail,
                        text: email,
                        style: footerStyle.copyWith(color: AppColors.accent),
                        iconColor: AppColors.accent,
                      ),
                    _IconText(
                      icon: AppIcons.location,
                      text: location,
                      style: footerStyle,
                      iconColor: AppColors.primaryLight,
                    ),
                  ],
                ),
                Text(
                  'HASH // 0XSR26-FLUTTER',
                  style: AppTextStyles.mono12.copyWith(
                    fontSize: AppScale.font(9.5),
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Philosopher's quote on learning, shown under the signature on narrow phones.
class _LearningQuote extends StatelessWidget {
  const _LearningQuote();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFaIcon(
          AppIcons.solid(FontAwesomeIcons.quoteLeft),
          color: AppColors.accent.withValues(alpha: 0.7),
          size: AppScale.icon(16),
        ),
        const SizedBox(height: 12),
        Text(
          'The roots of education are bitter, but the fruit is sweet.',
          textAlign: TextAlign.center,
          style: AppTextStyles.r14.copyWith(
            fontSize: AppScale.font(15.5),
            height: 1.6,
            fontStyle: FontStyle.italic,
            color: AppColors.textPrimary.withValues(alpha: 0.88),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 28,
          height: 2,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.accent, AppColors.primary],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'ARISTOTLE',
          style: AppTextStyles.mono12.copyWith(
            color: const Color(0xFFC4B5FD),
            fontSize: AppScale.font(10),
            fontWeight: FontWeight.w700,
            letterSpacing: 1.6,
          ),
        ),
      ],
    );
  }
}

class _IconText extends StatelessWidget {
  final IconData icon;
  final String text;
  final TextStyle style;
  final Color iconColor;

  const _IconText({
    required this.icon,
    required this.text,
    required this.style,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppFaIcon(icon, color: iconColor, size: AppScale.icon(12)),
        const SizedBox(width: 6),
        Flexible(child: Text(text, style: style)),
      ],
    );
  }
}

/// Small outlined mono button used in the card's header strips.
class _CardActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  const _CardActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.textPrimary,
  });

  @override
  State<_CardActionButton> createState() => _CardActionButtonState();
}

class _CardActionButtonState extends State<_CardActionButton> {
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.cardDark : _cardBody,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _hovered
                  ? widget.color.withValues(alpha: 0.6)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFaIcon(
                widget.icon,
                color: widget.color,
                size: AppScale.icon(11),
              ),
              const SizedBox(width: 7),
              Text(
                widget.label.toUpperCase(),
                style: AppTextStyles.mono12.copyWith(
                  color: widget.color,
                  fontSize: AppScale.font(9.5),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String value;
  final String label;

  const _StatTile({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 6, 12),
      decoration: BoxDecoration(
        color: _cardBody,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: AppTextStyles.sb24.copyWith(
                color: const Color(0xFFE0F2FE),
                fontSize: AppScale.font(AppScale.isMobile ? 18 : 21),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: AppTextStyles.mono12.copyWith(
                color: AppColors.textPrimary.withValues(alpha: 0.8),
                fontSize: AppScale.font(8.5),
                fontWeight: FontWeight.w700,
                letterSpacing: 0.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadoutRow extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  final Color? valueColor;
  final VoidCallback? onTap;

  const _ReadoutRow({
    required this.label,
    required this.value,
    this.highlight = false,
    this.valueColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.mono12.copyWith(fontSize: AppScale.font(9.5));
    Widget valueText = Text(
      value,
      textAlign: TextAlign.end,
      overflow: TextOverflow.ellipsis,
      style: highlight
          ? base.copyWith(
              color: AppColors.accent,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            )
          : AppTextStyles.r12.copyWith(
              color: valueColor ?? AppColors.textPrimary,
              fontSize: AppScale.font(11.5),
            ),
    );
    if (onTap != null) {
      valueText = MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: UiSound.click.withSound(onTap!),
          child: valueText,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(
            label,
            style: base.copyWith(
              color: AppColors.textSecondary.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Align(alignment: Alignment.centerRight, child: valueText),
          ),
        ],
      ),
    );
  }
}

/// Gradient (cyan → violet) L-brackets that sit just outside the card corners.
class _FramePainter extends CustomPainter {
  static const double inset = 8;

  const _FramePainter();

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
    const len = 22.0;
    final w = size.width;
    final h = size.height;

    final path = Path()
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
      ..lineTo(0, h - len);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _FramePainter oldDelegate) => false;
}

/// Renders a futuristic dynamic background utilizing CustomPaint.
/// Pauses painting animations automatically when off-screen to improve mobile runtime frame times.
class FuturisticBackground extends StatefulWidget {
  const FuturisticBackground({super.key, required this.child});

  final Widget child;

  @override
  State<FuturisticBackground> createState() => _FuturisticBackgroundState();
}

/// Pauses a widget's looping animations while it is scrolled out of view.
///
/// Listens to every ancestor [Scrollable] rather than one specific
/// controller, so it works on any screen (the home page, the project details
/// page) and through nested scroll views. [onVisibilityChanged] only fires
/// when visibility actually flips, not on every scroll tick. Tickers are
/// still muted by [TickerMode] for hidden routes and hidden card faces.
mixin _PauseWhenOffscreen<T extends StatefulWidget> on State<T> {
  final List<ScrollPosition> _scrollPositions = [];
  bool? _isOnscreen;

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

class _FuturisticBackgroundState extends State<FuturisticBackground>
    with SingleTickerProviderStateMixin, _PauseWhenOffscreen {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    );
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void onVisibilityChanged(bool visible) {
    if (visible) {
      if (!_controller.isAnimating) _controller.repeat();
    } else {
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: RepaintBoundary(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _FuturisticBgPainter(
                    animationValue: _controller.value,
                  ),
                );
              },
            ),
          ),
        ),
        RepaintBoundary(child: widget.child),
      ],
    );
  }
}

class _FuturisticBgPainter extends CustomPainter {
  _FuturisticBgPainter({required this.animationValue});

  final double animationValue;

  // Constant paints, allocated once instead of on every animation frame.
  static final Paint _gridPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.015)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  static final Paint _particlePaint = Paint()..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Tech Grid drawing: every line goes out in one drawRawPoints call
    // instead of one drawLine per line (~60 per frame on a wide band), which
    // matters most on web where each canvas call crosses into the renderer.
    const double step = 50.0;
    final double gridOffset = (animationValue * step) % step;

    // +1 per axis guards against floating-point drift adding a final line.
    final int columns = math.max(0, ((size.width - gridOffset) / step).ceil());
    final int rows = math.max(0, ((size.height - gridOffset) / step).ceil());
    final points = Float32List((columns + rows + 2) * 4);
    var i = 0;
    for (double x = gridOffset; x < size.width; x += step) {
      points
        ..[i++] = x
        ..[i++] = 0
        ..[i++] = x
        ..[i++] = size.height;
    }
    for (double y = gridOffset; y < size.height; y += step) {
      points
        ..[i++] = 0
        ..[i++] = y
        ..[i++] = size.width
        ..[i++] = y;
    }
    canvas.drawRawPoints(
      ui.PointMode.lines,
      i == points.length ? points : Float32List.sublistView(points, 0, i),
      _gridPaint,
    );

    // 2. Slow moving glow orbs
    final double radius1 = size.width * (AppScale.isDesktop ? 0.28 : 0.45);
    final double radius2 = size.width * (AppScale.isDesktop ? 0.32 : 0.5);
    final double radius3 = size.width * (AppScale.isDesktop ? 0.22 : 0.35);

    // Orb 1: Purple (Primary) drifting top-left to center-bottom
    final double orb1X =
        size.width * (0.3 + 0.12 * math.sin(animationValue * 2 * math.pi));
    final double orb1Y =
        size.height * (0.35 + 0.15 * math.cos(animationValue * 2 * math.pi));
    final orb1Paint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.primary.withValues(alpha: 0.12),
              AppColors.primary.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(orb1X, orb1Y), radius: radius1),
          );
    canvas.drawCircle(Offset(orb1X, orb1Y), radius1, orb1Paint);

    // Orb 2: Cyan (Accent) drifting right to bottom-left
    final double orb2X =
        size.width * (0.7 + 0.12 * math.cos(animationValue * 2 * math.pi));
    final double orb2Y =
        size.height * (0.45 + 0.12 * math.sin(animationValue * 2 * math.pi));
    final orb2Paint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.accent.withValues(alpha: 0.09),
              AppColors.accent.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(orb2X, orb2Y), radius: radius2),
          );
    canvas.drawCircle(Offset(orb2X, orb2Y), radius2, orb2Paint);

    // Orb 3: Violet (Primary Light) drifting top-center to center-right
    final double orb3X =
        size.width *
        (0.5 + 0.15 * math.sin((animationValue + 0.3) * 2 * math.pi));
    final double orb3Y =
        size.height *
        (0.25 + 0.08 * math.cos((animationValue + 0.3) * 2 * math.pi));
    final orb3Paint = Paint()
      ..shader =
          RadialGradient(
            colors: [
              AppColors.primaryLight.withValues(alpha: 0.05),
              AppColors.primaryLight.withValues(alpha: 0.0),
            ],
          ).createShader(
            Rect.fromCircle(center: Offset(orb3X, orb3Y), radius: radius3),
          );
    canvas.drawCircle(Offset(orb3X, orb3Y), radius3, orb3Paint);

    // 3. Floating particle dust
    const int particleCount = 15;
    for (int i = 0; i < particleCount; i++) {
      final double scaleX = (i * 17) % 100 / 100.0;
      final double scaleY = (i * 23) % 100 / 100.0;
      final double speedFactor = 0.8 + (i % 3) * 0.4;

      final double px =
          (scaleX * size.width +
              (math.sin(animationValue * 2 * math.pi * speedFactor + i) * 12)) %
          size.width;
      final double py =
          (scaleY * size.height -
              (animationValue * size.height * 0.25 * speedFactor)) %
          size.height;

      final double opacity =
          0.12 +
          0.12 * math.sin(animationValue * 2 * math.pi * speedFactor + i);
      final double pRadius = 1.2 + (i % 3) * 0.6;

      _particlePaint.color =
          (i % 2 == 0 ? AppColors.accent : AppColors.primaryLight).withValues(
            alpha: opacity,
          );

      canvas.drawCircle(Offset(px, py), pRadius, _particlePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _FuturisticBgPainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}

/// A rotating HUD visual illustration showcasing central logo and orbiting tech tags.
/// Performance-optimized to pause tickers when off-screen.
class FuturisticIllustration extends StatefulWidget {
  /// Optional explicit square size; falls back to breakpoint defaults.
  final double? size;

  const FuturisticIllustration({super.key, this.size});

  @override
  State<FuturisticIllustration> createState() => _FuturisticIllustrationState();
}

class _FuturisticIllustrationState extends State<FuturisticIllustration>
    with TickerProviderStateMixin, _PauseWhenOffscreen {
  late final AnimationController _rotationController;
  late final AnimationController _pulseController;
  late final Animation<double> _pulseAnimation;
  late final Listenable _orbitTick;
  HomeController? _homeController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 16),
    );
    _rotationController.repeat();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOutSine,
    );
    _pulseController.repeat(reverse: true);
    _orbitTick = Listenable.merge([_rotationController, _pulseAnimation]);

    if (Get.isRegistered<HomeController>()) {
      _homeController = Get.find<HomeController>();
    }
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  void onVisibilityChanged(bool visible) {
    if (visible) {
      if (!_rotationController.isAnimating) _rotationController.repeat();
      if (!_pulseController.isAnimating) {
        _pulseController.repeat(reverse: true);
      }
    } else {
      _rotationController.stop();
      _pulseController.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final double boxSize =
        widget.size ??
        (AppScale.isMobile
            ? 280
            : AppScale.isTablet
            ? 320
            : 420);
    final double nodeSize = AppScale.isMobile ? 36.0 : 42.0;

    // Static content is built once per build() and handed to the per-frame
    // builders. Passing the same widget instances back each tick lets the
    // element tree skip these subtrees instead of rebuilding them 60x/s.
    final flutterLogo = FlutterLogo(size: nodeSize * 0.52);
    final figmaLogo = FigmaVectorLogo(size: nodeSize * 0.50);
    final dartLogo = DartVectorLogo(size: nodeSize * 0.48);
    final fastApiLogo = FastApiVectorLogo(size: nodeSize * 0.48);
    final podCore = Center(
      child: Container(
        width: boxSize * 0.24,
        height: boxSize * 0.24,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.scaffoldDark.withValues(alpha: 0.95),
          border: Border.all(
            color: AppColors.border.withValues(alpha: 0.6),
            width: 1.0,
          ),
        ),
        child: Center(
          child: SvgPicture.asset(
            'assets/images/logo.svg',
            width: boxSize * 0.14,
            height: boxSize * 0.14,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );

    // 2. Central Glassmorphic Futuristic Core with Portfolio Logo
    Widget pod = AnimatedBuilder(
      animation: _pulseAnimation,
      child: podCore,
      builder: (context, child) {
        final pulse = _pulseAnimation.value;
        final scale = 0.96 + (pulse * 0.08);

        return SizedBox(
          key: _homeController?.heroCentralLogoKey,
          width: boxSize * 0.32,
          height: boxSize * 0.32,
          child: Transform.scale(
            scale: scale,
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceDark.withValues(alpha: 0.85),
                border: Border.all(
                  color: Color.lerp(
                    AppColors.primary,
                    AppColors.accent,
                    pulse,
                  )!.withValues(alpha: 0.5 + (pulse * 0.3)),
                  width: 2.0,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(
                      alpha: 0.28 + (pulse * 0.25),
                    ),
                    blurRadius: 18 + (pulse * 12),
                    spreadRadius: 2,
                  ),
                  BoxShadow(
                    color: AppColors.accent.withValues(
                      alpha: 0.22 + (pulse * 0.2),
                    ),
                    blurRadius: 30,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: child,
            ),
          ),
        );
      },
    );

    // The docked flag changes once per page load, so it is observed outside
    // the per-frame builder rather than re-running an Obx on every tick.
    final homeController = _homeController;
    if (homeController != null) {
      final animatedPod = pod;
      pod = Obx(
        () => Opacity(
          opacity: homeController.isHeroLogoDocked.value ? 1.0 : 0.0,
          child: animatedPod,
        ),
      );
    }

    // Own layer: the HUD repaints every frame, and without this boundary it
    // would re-record the surrounding card (text, large blurred shadows) too.
    return RepaintBoundary(
      child: SizedBox(
        width: boxSize,
        height: boxSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // 1. HUD Background, Cyber Sweeps & Orbiting Tech Nodes
            AnimatedBuilder(
              animation: _orbitTick,
              builder: (context, child) {
                final double rot = _rotationController.value;
                final double pulse = _pulseAnimation.value;
                final double centerCoord = boxSize / 2;
                final double r1 = boxSize * 0.38;
                final double r2 = boxSize * 0.27;

                // Outer Orbit: Flutter & Figma (clockwise, offset by pi)
                // Seamless 1 full revolution (2*pi) per cycle
                final double angleFlutter = rot * 2 * math.pi;
                final double nodeFlutterX =
                    centerCoord + r1 * math.cos(angleFlutter) - (nodeSize / 2);
                final double nodeFlutterY =
                    centerCoord + r1 * math.sin(angleFlutter) - (nodeSize / 2);

                final double angleFigma = angleFlutter + math.pi;
                final double nodeFigmaX =
                    centerCoord + r1 * math.cos(angleFigma) - (nodeSize / 2);
                final double nodeFigmaY =
                    centerCoord + r1 * math.sin(angleFigma) - (nodeSize / 2);

                // Inner Orbit: Dart & FastAPI (counter-clockwise, offset by pi)
                // Seamless 1 full revolution (-2*pi) per cycle without jump
                final double angleDart = -(rot * 2 * math.pi) + (math.pi / 2);
                final double nodeDartX =
                    centerCoord + r2 * math.cos(angleDart) - (nodeSize / 2);
                final double nodeDartY =
                    centerCoord + r2 * math.sin(angleDart) - (nodeSize / 2);

                final double angleFastApi = angleDart + math.pi;
                final double nodeFastApiX =
                    centerCoord + r2 * math.cos(angleFastApi) - (nodeSize / 2);
                final double nodeFastApiY =
                    centerCoord + r2 * math.sin(angleFastApi) - (nodeSize / 2);

                return Stack(
                  children: [
                    // Cyber HUD Canvas: trails and head beacons terminate exactly at avatar coordinates
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _IllustrationHudPainter(
                          angleFlutter: angleFlutter,
                          angleFigma: angleFigma,
                          angleDart: angleDart,
                          angleFastApi: angleFastApi,
                          rotationValue: rot,
                          pulseValue: pulse,
                        ),
                      ),
                    ),

                    // Tech Avatar Node: Flutter (Directly on top of Outer Orbit Head 1)
                    _buildOrbitNode(
                      x: nodeFlutterX,
                      y: nodeFlutterY,
                      size: nodeSize,
                      pulse: pulse,
                      color: const Color(0xFF02569B),
                      accentColor: const Color(0xFF00C4FF),
                      child: flutterLogo,
                    ),

                    // Tech Avatar Node: Figma (Directly on top of Outer Orbit Head 2)
                    _buildOrbitNode(
                      x: nodeFigmaX,
                      y: nodeFigmaY,
                      size: nodeSize,
                      pulse: pulse,
                      color: const Color(0xFFF24E1E),
                      accentColor: const Color(0xFFA259FF),
                      child: figmaLogo,
                    ),

                    // Tech Avatar Node: Dart (Directly on top of Inner Orbit Head 1)
                    _buildOrbitNode(
                      x: nodeDartX,
                      y: nodeDartY,
                      size: nodeSize,
                      pulse: pulse,
                      color: const Color(0xFF007ACC),
                      accentColor: const Color(0xFF00C4FF),
                      child: dartLogo,
                    ),

                    // Tech Avatar Node: FastAPI (Directly on top of Inner Orbit Head 2)
                    _buildOrbitNode(
                      x: nodeFastApiX,
                      y: nodeFastApiY,
                      size: nodeSize,
                      pulse: pulse,
                      color: const Color(0xFF009485),
                      accentColor: const Color(0xFF05D3B4),
                      child: fastApiLogo,
                    ),
                  ],
                );
              },
            ),

            pod,
          ],
        ),
      ),
    );
  }

  Widget _buildOrbitNode({
    required double x,
    required double y,
    required double size,
    required double pulse,
    required Color color,
    required Color accentColor,
    required Widget child,
  }) {
    final double nodeScale = 0.96 + (pulse * 0.06);

    return Positioned(
      left: x,
      top: y,
      child: Transform.scale(
        scale: nodeScale,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.surfaceDark.withValues(alpha: 0.92),
            border: Border.all(
              color: Color.lerp(
                color,
                accentColor,
                pulse,
              )!.withValues(alpha: 0.6 + (pulse * 0.25)),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35 + (pulse * 0.2)),
                blurRadius: 10 + (pulse * 4),
                spreadRadius: 1,
              ),
              BoxShadow(
                color: accentColor.withValues(alpha: 0.18),
                blurRadius: 18,
              ),
            ],
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}

/// Advanced Futuristic HUD Painter with orbiting sweep gradients that
/// stream directly behind the 4 tech avatar heads.
class _IllustrationHudPainter extends CustomPainter {
  _IllustrationHudPainter({
    required this.angleFlutter,
    required this.angleFigma,
    required this.angleDart,
    required this.angleFastApi,
    required this.rotationValue,
    required this.pulseValue,
  });

  final double angleFlutter;
  final double angleFigma;
  final double angleDart;
  final double angleFastApi;
  final double rotationValue;
  final double pulseValue;

  // Paints that never change, allocated once instead of on every frame.
  static final Paint _guidePaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.06)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  static final Paint _tickPaint = Paint()
    ..color = AppColors.border.withValues(alpha: 0.5)
    ..strokeWidth = 1.0;
  static final Paint _majorTickPaint = Paint()
    ..color = AppColors.accent.withValues(alpha: 0.6)
    ..strokeWidth = 1.5;
  static final Paint _outerRingPaint = Paint()
    ..color = AppColors.border.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.0;
  static final Paint _innerRingPaint = Paint()
    ..color = AppColors.border.withValues(alpha: 0.4)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    // 1. Ambient Background Halo Bloom
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.accent.withValues(alpha: 0.12 + (pulseValue * 0.08)),
          AppColors.primary.withValues(alpha: 0.06 + (pulseValue * 0.05)),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: maxRadius * 0.9));
    canvas.drawCircle(center, maxRadius * 0.9, haloPaint);

    // 2. Corner HUD Brackets
    final bracketPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.3 + (pulseValue * 0.2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final double pad = 12.0;
    final double len = 18.0;

    // Top-Left bracket
    canvas.drawPath(
      Path()
        ..moveTo(pad, pad + len)
        ..lineTo(pad, pad)
        ..lineTo(pad + len, pad),
      bracketPaint,
    );
    // Top-Right bracket
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad, pad + len)
        ..lineTo(size.width - pad, pad)
        ..lineTo(size.width - pad - len, pad),
      bracketPaint,
    );
    // Bottom-Left bracket
    canvas.drawPath(
      Path()
        ..moveTo(pad, size.height - pad - len)
        ..lineTo(pad, size.height - pad)
        ..lineTo(pad + len, size.height - pad),
      bracketPaint,
    );
    // Bottom-Right bracket
    canvas.drawPath(
      Path()
        ..moveTo(size.width - pad, size.height - pad - len)
        ..lineTo(size.width - pad, size.height - pad)
        ..lineTo(size.width - pad - len, size.height - pad),
      bracketPaint,
    );

    // 3. Segmented Crosshair Guidelines with Center Core Clearance
    final guidePaint = _guidePaint;
    final double coreClearance = size.width * 0.18;

    // Vertical guides
    canvas.drawLine(
      Offset(center.dx, pad + len),
      Offset(center.dx, center.dy - coreClearance),
      guidePaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy + coreClearance),
      Offset(center.dx, size.height - pad - len),
      guidePaint,
    );
    // Horizontal guides
    canvas.drawLine(
      Offset(pad + len, center.dy),
      Offset(center.dx - coreClearance, center.dy),
      guidePaint,
    );
    canvas.drawLine(
      Offset(center.dx + coreClearance, center.dy),
      Offset(size.width - pad - len, center.dy),
      guidePaint,
    );

    // 4. Outer Peripheral Compass Tech Ticks (24 ticks)
    final tickRadius = size.width * 0.44;
    final tickPaint = _tickPaint;
    final majorTickPaint = _majorTickPaint;

    for (int i = 0; i < 24; i++) {
      final double angle = i * (2 * math.pi / 24);
      final bool isCardinal = i % 6 == 0;
      final double tickLength = isCardinal ? 6.0 : 3.5;
      final p1 = Offset(
        center.dx + (tickRadius - tickLength) * math.cos(angle),
        center.dy + (tickRadius - tickLength) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + tickRadius * math.cos(angle),
        center.dy + tickRadius * math.sin(angle),
      );
      canvas.drawLine(p1, p2, isCardinal ? majorTickPaint : tickPaint);
    }

    // 5. Outer Orbit Track & Trails (r1 = size.width * 0.38, moving clockwise)
    final double r1 = size.width * 0.38;
    canvas.drawCircle(center, r1, _outerRingPaint);

    const double trailOuter = math.pi * 0.55; // ~100 degrees trail length

    // 5a. Flutter Arc Trail (Terminating right at Flutter Avatar Head)
    final flutterArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: trailOuter,
        transform: GradientRotation(angleFlutter - trailOuter),
        colors: [
          Colors.transparent,
          const Color(0xFF00C4FF).withValues(alpha: 0.3),
          const Color(0xFF00C4FF),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r1));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r1),
      angleFlutter - trailOuter,
      trailOuter,
      false,
      flutterArcPaint,
    );

    // Glowing head beacon directly under Flutter Avatar
    final pFlutterX = center.dx + r1 * math.cos(angleFlutter);
    final pFlutterY = center.dy + r1 * math.sin(angleFlutter);
    canvas.drawCircle(
      Offset(pFlutterX, pFlutterY),
      8.0 + (pulseValue * 3.0),
      Paint()
        ..color = const Color(0xFF00C4FF).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // 5b. Figma Arc Trail (Terminating right at Figma Avatar Head)
    final figmaArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: trailOuter,
        transform: GradientRotation(angleFigma - trailOuter),
        colors: [
          Colors.transparent,
          const Color(0xFFA259FF).withValues(alpha: 0.3),
          const Color(0xFFF24E1E),
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r1));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r1),
      angleFigma - trailOuter,
      trailOuter,
      false,
      figmaArcPaint,
    );

    // Glowing head beacon directly under Figma Avatar
    final pFigmaX = center.dx + r1 * math.cos(angleFigma);
    final pFigmaY = center.dy + r1 * math.sin(angleFigma);
    canvas.drawCircle(
      Offset(pFigmaX, pFigmaY),
      8.0 + (pulseValue * 3.0),
      Paint()
        ..color = const Color(0xFFF24E1E).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );

    // 6. Inner Orbit Track & Trails (r2 = size.width * 0.27, counter-clockwise)
    final double r2 = size.width * 0.27;
    canvas.drawCircle(center, r2, _innerRingPaint);

    const double trailInner = math.pi * 0.48; // ~86 degrees trail length

    // 6a. Dart Arc Trail (Streaming behind Dart Avatar Head)
    final dartArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: trailInner,
        transform: GradientRotation(angleDart),
        colors: [
          const Color(0xFF00C4FF),
          const Color(0xFF00C4FF).withValues(alpha: 0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r2));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r2),
      angleDart,
      trailInner,
      false,
      dartArcPaint,
    );

    // Glowing head beacon directly under Dart Avatar
    final pDartX = center.dx + r2 * math.cos(angleDart);
    final pDartY = center.dy + r2 * math.sin(angleDart);
    canvas.drawCircle(
      Offset(pDartX, pDartY),
      7.0 + (pulseValue * 2.5),
      Paint()
        ..color = const Color(0xFF00C4FF).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // 6b. FastAPI Arc Trail (Streaming behind FastAPI Avatar Head)
    final fastApiArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        startAngle: 0.0,
        endAngle: trailInner,
        transform: GradientRotation(angleFastApi),
        colors: [
          const Color(0xFF05D3B4),
          const Color(0xFF009485).withValues(alpha: 0.3),
          Colors.transparent,
        ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: r2));

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: r2),
      angleFastApi,
      trailInner,
      false,
      fastApiArcPaint,
    );

    // Glowing head beacon directly under FastAPI Avatar
    final pFastApiX = center.dx + r2 * math.cos(angleFastApi);
    final pFastApiY = center.dy + r2 * math.sin(angleFastApi);
    canvas.drawCircle(
      Offset(pFastApiX, pFastApiY),
      7.0 + (pulseValue * 2.5),
      Paint()
        ..color = const Color(0xFF05D3B4).withValues(alpha: 0.6)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );

    // 7. Intermediate Rotating Cyber Dashed Ring (r = size.width * 0.19)
    final double rCyber = size.width * 0.19;
    final cyberDashPaint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.3 + (pulseValue * 0.2))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const int dashCount = 16;
    final double dashAngle = 2 * math.pi / dashCount;
    // Exactly 1 full cycle per rotation cycle for seamless looping
    final double dashRot = rotationValue * 2 * math.pi;
    for (int i = 0; i < dashCount; i++) {
      final double start = dashRot + (i * dashAngle);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: rCyber),
        start,
        dashAngle * 0.45,
        false,
        cyberDashPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _IllustrationHudPainter oldDelegate) {
    return oldDelegate.angleFlutter != angleFlutter ||
        oldDelegate.rotationValue != rotationValue ||
        oldDelegate.pulseValue != pulseValue;
  }
}

class DartVectorLogo extends StatelessWidget {
  const DartVectorLogo({super.key, this.size = 24.0});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DartLogoPainter()),
    );
  }
}

class _DartLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw the three facets of the Dart Logo
    // 1. Top-Left facet (Light Cyan)
    final path1 = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.15, h * 0.5)
      ..lineTo(w * 0.5, h * 0.55)
      ..close();
    final paint1 = Paint()
      ..color = const Color(0xFF00C4FF)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path1, paint1);

    // 2. Bottom-Left facet (Medium Blue)
    final path2 = Path()
      ..moveTo(w * 0.15, h * 0.5)
      ..lineTo(w * 0.5, h * 0.9)
      ..lineTo(w * 0.5, h * 0.55)
      ..close();
    final paint2 = Paint()
      ..color = const Color(0xFF007ACC)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path2, paint2);

    // 3. Right facet (Dark Blue)
    final path3 = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.85, h * 0.5)
      ..lineTo(w * 0.5, h * 0.9)
      ..close();
    final paint3 = Paint()
      ..color = const Color(0xFF01579B)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path3, paint3);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FigmaVectorLogo extends StatelessWidget {
  const FigmaVectorLogo({super.key, this.size = 24.0});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FigmaLogoPainter()),
    );
  }
}

class _FigmaLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = w * 0.14;

    // Top-Left (Orange-Red: 0xFFF24E1E)
    final paint1 = Paint()
      ..color = const Color(0xFFF24E1E)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.22, h * 0.16, w * 0.5, h * 0.44),
        topLeft: Radius.circular(r),
        bottomLeft: Radius.circular(r),
      ),
      paint1,
    );

    // Top-Right (Orange-Yellow: 0xFFFF7262)
    final paint2 = Paint()
      ..color = const Color(0xFFFF7262)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.64, h * 0.3), r, paint2);

    // Mid-Left (Purple: 0xFFA259FF)
    final paint3 = Paint()
      ..color = const Color(0xFFA259FF)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.22, h * 0.44, w * 0.5, h * 0.72),
        topLeft: Radius.circular(r),
        bottomLeft: Radius.circular(r),
      ),
      paint3,
    );

    // Mid-Right (Blue: 0xFF1ABC9C)
    final paint4 = Paint()
      ..color = const Color(0xFF1ABC9C)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.64, h * 0.58), r, paint4);

    // Bottom-Left (Green: 0xFF0ACF83)
    final paint5 = Paint()
      ..color = const Color(0xFF0ACF83)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTRB(w * 0.22, h * 0.72, w * 0.5, h * 1.0),
        topLeft: Radius.circular(r),
        bottomLeft: Radius.circular(r),
        bottomRight: Radius.circular(r),
      ),
      paint5,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FastApiVectorLogo extends StatelessWidget {
  const FastApiVectorLogo({super.key, this.size = 24.0});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _FastApiLogoPainter()),
    );
  }
}

class _FastApiLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Draw Teal background circle
    final bgPaint = Paint()
      ..color = const Color(0xFF009485)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.45, bgPaint);

    // Draw bright cyan/green lightning bolt
    final path = Path()
      ..moveTo(w * 0.58, h * 0.22)
      ..lineTo(w * 0.32, h * 0.55)
      ..lineTo(w * 0.52, h * 0.55)
      ..lineTo(w * 0.42, h * 0.82)
      ..lineTo(w * 0.68, h * 0.45)
      ..lineTo(w * 0.48, h * 0.45)
      ..close();

    final boltPaint = Paint()
      ..color = const Color(0xFF05D3B4)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, boltPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A status dot that pulses.
/// Set dynamic opacity directly in Container BoxDecoration color & shadow rather than using the expensive Opacity widget.
/// Performance-optimized to pause tickers when off-screen.
class PulsingStatusDot extends StatefulWidget {
  const PulsingStatusDot({super.key, required this.color});
  final Color color;

  @override
  State<PulsingStatusDot> createState() => _PulsingStatusDotState();
}

class _PulsingStatusDotState extends State<PulsingStatusDot>
    with SingleTickerProviderStateMixin, _PauseWhenOffscreen {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );
    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void onVisibilityChanged(bool visible) {
    if (visible) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    // The dot repaints every frame. Its own layer keeps that from
    // re-recording the hero card around it (text, three large blurred
    // shadows) at 60 fps; the fixed 5x5 size already stops relayout.
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          final opacity = 0.5 + (_controller.value * 0.5);
          final baseColor = widget.color.withValues(alpha: opacity);
          return Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: baseColor,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.color.withValues(alpha: opacity * 0.4),
                  blurRadius: 3 + (_controller.value * 3),
                  spreadRadius: 0.5 + (_controller.value * 0.5),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Square, outlined icon button used in the "Find me on" row.
class _SocialIconButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  const _SocialIconButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  State<_SocialIconButton> createState() => _SocialIconButtonState();
}

class _SocialIconButtonState extends State<_SocialIconButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final size = AppScale.isMobile ? 34.0 : 40.0;
    return Tooltip(
      message: widget.label,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: GestureDetector(
          onTap: UiSound.click.withSound(widget.onPressed),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: _hovered ? AppColors.cardDark : _cardStrip,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: _hovered
                    ? AppColors.primaryLight.withValues(alpha: 0.6)
                    : AppColors.border,
              ),
            ),
            child: Center(
              child: AppFaIcon(
                widget.icon,
                color: _hovered
                    ? AppColors.textPrimary
                    : AppColors.textPrimary.withValues(alpha: 0.75),
                size: AppScale.icon(AppScale.isMobile ? 14 : 15),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Rectangular call-to-action button used on the visiting card. The primary
/// variant has a violet → teal gradient; the secondary one is a dark outlined
/// surface. Icon sits before the label.
class _CardCtaButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool primary;

  const _CardCtaButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.primary = false,
  });

  @override
  State<_CardCtaButton> createState() => _CardCtaButtonState();
}

class _CardCtaButtonState extends State<_CardCtaButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isMobile = AppScale.isMobile;
    final primary = widget.primary;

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
        onTap: UiSound.click.withSound(widget.onPressed),
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 13 : 22,
              vertical: isMobile ? 10 : 14,
            ),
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
                  : (_hovered ? AppColors.cardDark : _cardStrip),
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
              mainAxisSize: MainAxisSize.min,
              children: [
                AppFaIcon(
                  widget.icon,
                  color: Colors.white,
                  size: AppScale.icon(isMobile ? 12 : 13),
                ),
                SizedBox(width: isMobile ? 7 : 10),
                Text(
                  widget.label,
                  style: AppTextStyles.r14.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: AppScale.font(isMobile ? 13 : 14.5),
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
