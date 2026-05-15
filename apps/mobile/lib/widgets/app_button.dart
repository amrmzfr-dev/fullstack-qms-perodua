import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

enum AppButtonVariant { primary, outlined, ghost }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = enabled ? onPressed : null;
    switch (variant) {
      case AppButtonVariant.primary:
        final bool active = effectiveOnPressed != null;
        return Opacity(
          opacity: active ? 1.0 : 0.45,
          child: Container(
            width: double.infinity,
            height: AppTokens.buttonHeight,
            decoration: BoxDecoration(
              gradient: AppTokens.primaryGradient,
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
              boxShadow: active ? AppTokens.primaryShadow : null,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
              child: InkWell(
                onTap: effectiveOnPressed,
                borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                splashColor: Colors.white.withValues(alpha: 0.15),
                highlightColor: Colors.white.withValues(alpha: 0.08),
                child: Center(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
              ),
            ),
          ),
        );

      case AppButtonVariant.outlined:
        return SizedBox(
          width: double.infinity,
          height: AppTokens.buttonHeight,
          child: OutlinedButton(
            onPressed: effectiveOnPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTokens.primary,
              side: const BorderSide(color: AppTokens.primary, width: 1.5),
              backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTokens.primary),
            ),
          ),
        );

      case AppButtonVariant.ghost:
        return SizedBox(
          width: double.infinity,
          height: AppTokens.buttonHeight,
          child: TextButton(
            onPressed: effectiveOnPressed,
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppTokens.primary),
            ),
          ),
        );
    }
  }
}
