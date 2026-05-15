import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class StepHeader extends StatelessWidget {
  const StepHeader({super.key, required this.currentStep, required this.totalSteps});

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            "Step $currentStep of $totalSteps",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTokens.primary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: currentStep / totalSteps,
              backgroundColor: Theme.of(context).colorScheme.outline,
              valueColor: const AlwaysStoppedAnimation<Color>(AppTokens.primary),
              minHeight: 5,
            ),
          ),
        ],
      ),
    );
  }
}
