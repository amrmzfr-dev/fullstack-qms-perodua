import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final String status;

  (Color, IconData, String) _map(BuildContext context) {
    final Color fallback = Theme.of(context).colorScheme.onSurfaceVariant;
    switch (status) {
      case "waiting":
        return (AppTokens.statusWaiting, Icons.hourglass_top_rounded, "Waiting");
      case "serving":
        return (AppTokens.statusServing, Icons.check_circle_rounded, "Your Turn");
      case "completed":
        return (AppTokens.statusCompleted, Icons.done_all_rounded, "Done");
      case "cancelled":
        return (AppTokens.statusCancelled, Icons.cancel_rounded, "Cancelled");
      default:
        return (fallback, Icons.circle_outlined, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String label) = _map(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppTokens.borderRadiusChip),
        border: Border.all(color: color.withValues(alpha: 0.28), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
          ),
        ],
      ),
    );
  }
}
