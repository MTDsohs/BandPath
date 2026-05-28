import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_sizes.dart';

enum AppButtonType { primary, secondary, outline, ghost, danger }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = AppButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
    this.height = AppSizes.buttonHeight,
  });

  final String text;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;
  final double height;

  Color get _backgroundColor {
    switch (type) {
      case AppButtonType.primary:
        return AppColors.primary;
      case AppButtonType.secondary:
        return AppColors.secondary;
      case AppButtonType.danger:
        return AppColors.danger;
      case AppButtonType.outline:
      case AppButtonType.ghost:
        return Colors.transparent;
    }
  }

  Color get _foregroundColor {
    switch (type) {
      case AppButtonType.outline:
      case AppButtonType.ghost:
        return AppColors.primary;
      default:
        return Colors.white;
    }
  }

  BorderSide get _borderSide {
    if (type == AppButtonType.outline) {
      return const BorderSide(color: AppColors.primary, width: 1.2);
    }
    return BorderSide.none;
  }

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: ElevatedButton(
        onPressed: isDisabled ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _backgroundColor,
          foregroundColor: _foregroundColor,
          disabledBackgroundColor: AppColors.border,
          disabledForegroundColor: AppColors.textMuted,
          elevation: type == AppButtonType.ghost ? 0 : 1,
          shadowColor: Colors.black.withValues(alpha: 0.08),
          side: _borderSide,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
        ),
        child:
            isLoading
                ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                : Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18),
                      const SizedBox(width: AppSizes.sm),
                    ],
                    Text(
                      text,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
      ),
    );
  }
}
