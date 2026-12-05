import 'package:flutter/material.dart';
import 'package:saurav_portfolio/infrastructure/theme/app_scale.dart';
import 'package:saurav_portfolio/infrastructure/theme/colors.dart';
import 'package:saurav_portfolio/infrastructure/theme/text_styles.dart';
import 'package:saurav_portfolio/widgets/icons/app_fa_icon.dart';

/// Labelled form field: small label above a flat, softly rounded input with an
/// optional leading icon.
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
    this.prefixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;
  final IconData? prefixIcon;

  @override
  Widget build(BuildContext context) {
    OutlineInputBorder outline(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(6),
      borderSide: BorderSide(color: color),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTextStyles.r14.copyWith(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: AppScale.font(13),
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          validator: validator,
          keyboardType: keyboardType,
          maxLines: maxLines,
          cursorColor: AppColors.primaryLight,
          style: AppTextStyles.r14.copyWith(
            color: AppColors.textPrimary,
            fontSize: AppScale.font(13.5),
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AppTextStyles.r14.copyWith(
              fontSize: AppScale.font(13.5),
              color: AppColors.textSecondary.withValues(alpha: 0.8),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            prefixIcon: prefixIcon == null
                ? null
                : Padding(
                    padding: const EdgeInsets.only(left: 14, right: 10),
                    child: AppFaIcon(
                      prefixIcon!,
                      color: AppColors.textSecondary,
                      size: AppScale.icon(13),
                    ),
                  ),
            prefixIconConstraints: const BoxConstraints(minWidth: 0),
            filled: true,
            fillColor: AppColors.cardDark,
            border: outline(AppColors.border),
            enabledBorder: outline(AppColors.border),
            focusedBorder: outline(AppColors.primary.withValues(alpha: 0.8)),
            errorBorder: outline(AppColors.error.withValues(alpha: 0.7)),
            focusedErrorBorder: outline(AppColors.error),
          ),
        ),
      ],
    );
  }
}
