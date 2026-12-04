import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:saurav_portfolio/data/models/portfolio/profile.model.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_icons.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/presentation/home/controllers/home.controller.dart';
import 'package:saurav_portfolio/presentation/home/widgets/section_layout.dart';
import 'package:saurav_portfolio/widgets/buttons/primary_button.dart';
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
            const SizedBox(height: 20),
            Obx(() {
              if (controller.isSubmitting.value) {
                return const LoadingSpinner();
              }
              return PrimaryButton(
                label: 'Send Message',
                onPressed: controller.submitContactForm,
                icon: AppIcons.send,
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
          width: AppScale.icon(34),
          height: AppScale.icon(34),
          decoration: BoxDecoration(
            color: AppColors.scaffoldDark,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: AppColors.border),
          ),
          child: Center(
            child: AppFaIcon(
              icon,
              color: AppColors.textSecondary,
              size: AppScale.icon(13),
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HomeEyebrow(label),
              const SizedBox(height: 3),
              Text(
                value,
                style: AppTextStyles.r12.copyWith(
                  color: AppColors.textPrimary.withValues(alpha: 0.9),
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
      child: GestureDetector(onTap: onTap, child: row),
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
        onTap: widget.onTap,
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
