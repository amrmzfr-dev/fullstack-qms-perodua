import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(AppTokens.paddingCard),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
        boxShadow: AppTheme.cardShadow(context),
      ),
      child: child,
    );
  }
}
