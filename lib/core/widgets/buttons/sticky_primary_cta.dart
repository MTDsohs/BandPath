import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';
import 'app_button.dart';

class StickyPrimaryCta extends StatelessWidget {
  const StickyPrimaryCta({
    super.key,
    required this.text,
    this.onPressed,
    this.secondaryText,
    this.onSecondaryPressed,
    this.isLoading = false,
  });

  final String text;
  final VoidCallback? onPressed;
  final String? secondaryText;
  final VoidCallback? onSecondaryPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.lg,
          AppSizes.md,
          AppSizes.lg,
          AppSizes.lg,
        ),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: const Border(top: BorderSide(color: AppColors.border)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 18,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppButton(text: text, onPressed: onPressed, isLoading: isLoading),
            if (secondaryText != null) ...[
              const SizedBox(height: AppSizes.sm),
              AppButton(
                text: secondaryText!,
                onPressed: onSecondaryPressed,
                type: AppButtonType.ghost,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
