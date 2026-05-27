// lib/shared/widgets/app_button.dart
import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, outlined, text, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final AppButtonVariant variant;
  final IconData? leadingIcon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.variant = AppButtonVariant.primary,
    this.leadingIcon,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final child = isLoading
        ? SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: _foregroundColor(colorScheme),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leadingIcon != null) ...[
                Icon(leadingIcon, size: 18),
                const SizedBox(width: 8),
              ],
              Text(label),
            ],
          );

    final effectiveWidth = width ?? double.infinity;

    switch (variant) {
      case AppButtonVariant.primary:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: ElevatedButton(onPressed: isLoading ? null : onPressed, child: child),
        );
      case AppButtonVariant.secondary:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: FilledButton.tonal(onPressed: isLoading ? null : onPressed, child: child),
        );
      case AppButtonVariant.outlined:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: OutlinedButton(onPressed: isLoading ? null : onPressed, child: child),
        );
      case AppButtonVariant.text:
        return TextButton(onPressed: isLoading ? null : onPressed, child: child);
      case AppButtonVariant.danger:
        return SizedBox(
          width: effectiveWidth,
          height: height,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: colorScheme.error,
              foregroundColor: colorScheme.onError,
            ),
            onPressed: isLoading ? null : onPressed,
            child: child,
          ),
        );
    }
  }

  Color _foregroundColor(ColorScheme colorScheme) {
    return switch (variant) {
      AppButtonVariant.primary => colorScheme.onPrimary,
      AppButtonVariant.secondary => colorScheme.onSecondaryContainer,
      AppButtonVariant.outlined => colorScheme.primary,
      AppButtonVariant.text => colorScheme.primary,
      AppButtonVariant.danger => colorScheme.onError,
    };
  }
}

