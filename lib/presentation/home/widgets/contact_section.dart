import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/utils/ui_sound/ui_sound.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:saurav_portfolio/widgets/form_fields/app_text_field.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';
import 'package:saurav_portfolio/widgets/loaders/loading_spinner.dart';

/// Contact section: intro + contact details on the left, message form on the right.
class ContactSection extends StatefulWidget {
  final ProfileModel? profile;

  const ContactSection({super.key, required this.profile});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final controller = Get.find<HomeController>();
    final profile = widget.profile;
    final email = profile?.email ?? '';
    final location = profile?.location ?? 'Rishikesh, Uttarakhand, India';

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const HomeSectionHeader(eyebrow: 'Contact', title: 'Get in Touch'),
      ],
    );

    final infoCard = HomeCard(
      padding: EdgeInsets.all(AppScale.isMobile ? 16 : 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ContactInfoRow(
            icon: AppIcons.location,
            label: 'Location',
            value: location,
          ),
          if (email.isNotEmpty) ...[
            const SizedBox(height: 18),
            _ContactInfoRow(
              icon: AppIcons.mail,
              label: 'Email address',
              value: email,
              onTap: () => controller.openExternalLink('mailto:$email'),
            ),
          ],
          const SizedBox(height: 20),
          Divider(height: 1, color: AppColors.border.withValues(alpha: 0.8)),
          const SizedBox(height: 18),
          const HomeEyebrow('Social channels'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_hasLink(profile?.githubUrl))
                _SocialLinkButton(
                  icon: AppIcons.github,
                  label: 'GitHub',
                  onTap: () => controller.openExternalLink(profile!.githubUrl),
                ),
              if (_hasLink(profile?.linkedInUrl))
                _SocialLinkButton(
                  icon: AppIcons.linkedin,
                  label: 'LinkedIn',
                  onTap: () =>
                      controller.openExternalLink(profile!.linkedInUrl),
                ),
            ],
          ),
        ],
      ),
    );

    final formCard = HomeCard(
      padding: EdgeInsets.all(AppScale.isMobile ? 16 : 24),
      child: Form(
        key: controller.contactFormKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: controller.nameController,
              label: 'Name',
              hint: 'Your name',
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Name is required'
                  : null,
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller.emailController,
              label: 'Email',
              hint: 'you@example.com',
              prefixIcon: AppIcons.regular(FontAwesomeIcons.envelope),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Email is required';
                }
                if (!GetUtils.isEmail(value.trim())) {
                  return 'Enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            AppTextField(
              controller: controller.messageController,
              label: 'Message',
              hint: 'Tell me about your project or role...',
              maxLines: 5,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Message is required'
                  : null,
            ),
            const SizedBox(height: 22),
            Obx(() {
              if (controller.isSubmitting.value) {
                return const LoadingSpinner();
              }
              return _SendButton(
                onPressed: controller.submitContactForm,
                expand: AppScale.isMobile,
              );
            }),
          ],
        ),
      ),
    );

    return HomeSectionShell(
      tinted: true,
      child: AppScale.isDesktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [intro, const SizedBox(height: 28), infoCard],
                  ),
                ),
                const SizedBox(width: 28),
                Expanded(child: formCard),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                intro,
                const SizedBox(height: 24),
                infoCard,
                const SizedBox(height: 16),
                formCard,
              ],
            ),
    );
  }

  bool _hasLink(String? url) => url != null && url.isNotEmpty && url != '#';
}

/// Rectangular violet → teal "Send Message" button (matches the hero CTA).
class _SendButton extends StatefulWidget {
  final VoidCallback onPressed;
  final bool expand;

  const _SendButton({required this.onPressed, this.expand = false});

  @override
  State<_SendButton> createState() => _SendButtonState();
}

class _SendButtonState extends State<_SendButton> {
  bool _hovered = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final button = MouseRegion(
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
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 13),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.primary,
                  _hovered ? const Color(0xFF0E8FA6) : const Color(0xFF0F766E),
                ],
              ),
              borderRadius: BorderRadius.circular(6),
              boxShadow: _hovered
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppFaIcon(
                  AppIcons.regular(FontAwesomeIcons.paperPlane),
                  color: Colors.white,
                  size: AppScale.icon(13),
                ),
                const SizedBox(width: 10),
                Text(
                  'Send Message',
                  style: AppTextStyles.r14.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: AppScale.font(14),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return widget.expand
        ? SizedBox(width: double.infinity, child: button)
        : button;
  }
}

class _ContactInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  const _ContactInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final row = Row(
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
              size: AppScale.icon(14),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeEyebrow(label),
              const SizedBox(height: 4),
              Text(
                value,
                style: AppTextStyles.r14.copyWith(
                  fontSize: AppScale.font(13.5),
                  // Tappable values (email) take the lavender link colour.
                  color: onTap != null
                      ? const Color(0xFFC4B5FD)
                      : AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    if (onTap == null) return row;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: UiSound.click.withSound(onTap!),
        child: row,
      ),
    );
  }
}

class _SocialLinkButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _SocialLinkButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_SocialLinkButton> createState() => _SocialLinkButtonState();
}

class _SocialLinkButtonState extends State<_SocialLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final color = _hovered ? AppColors.textPrimary : AppColors.textSecondary;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: UiSound.click.withSound(widget.onTap),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: _hovered ? AppColors.cardDark : AppColors.scaffoldDark,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: _hovered
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppFaIcon(widget.icon, color: color, size: AppScale.icon(12)),
              const SizedBox(width: 8),
              Text(
                widget.label,
                style: AppTextStyles.r12.copyWith(
                  color: color,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
