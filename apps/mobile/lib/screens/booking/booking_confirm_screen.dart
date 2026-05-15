import "package:flutter/material.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/services/local_storage.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/app_button.dart";

class BookingConfirmScreen extends StatefulWidget {
  const BookingConfirmScreen({super.key});

  @override
  State<BookingConfirmScreen> createState() => _BookingConfirmScreenState();
}

class _BookingConfirmScreenState extends State<BookingConfirmScreen> {
  bool _loading = false;

  Future<void> _confirm(Map<String, dynamic> args) async {
    setState(() => _loading = true);
    try {
      final device = await LocalStorage.getOrCreateDeviceToken();
      final scheduled = args["scheduled_date"] as DateTime;
      final booking = await ApiService().createBooking(
        branchId: args["branch_id"] as String,
        carModelId: args["car_model_id"] as String,
        serviceType: args["service_type"] as String,
        scheduledDate: scheduled,
        deviceToken: device,
      );
      final String branchName = args["branch_name"] as String? ?? "";
      final String carName = args["car_name"] as String? ?? "";
      final String service = args["service_type"] as String? ?? "";
      final String summary = "${_capService(service)} · $carName · $branchName";
      await LocalStorage.saveBookingDetails(booking.id, summary);
      if (!mounted) return;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext ctx) {
          final ref = booking.id.length >= 8 ? booking.id.substring(0, 8) : booking.id;
          return Container(
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.outline,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF34C759), Color(0xFF1A9E3F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF34C759).withValues(alpha: 0.35),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.check_rounded, color: Colors.white, size: 36),
                ),
                const SizedBox(height: 16),
                Text(
                  "Booking Confirmed!",
                  style: Theme.of(ctx).textTheme.headlineMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  "Your booking has been saved to this device.",
                  style: Theme.of(ctx).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: Theme.of(ctx).colorScheme.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.tag_rounded, size: 14, color: Theme.of(ctx).colorScheme.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        "Ref: #$ref",
                        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(ctx).colorScheme.onSurface,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                AppButton(
                  label: "Back to Home",
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
                  },
                ),
              ],
            ),
          );
        },
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Booking saved")));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: AppTokens.statusCancelled, content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  static String _capService(String raw) {
    if (raw.isEmpty) return raw;
    return "${raw[0].toUpperCase()}${raw.length > 1 ? raw.substring(1) : ""}";
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? <String, dynamic>{};
    final branchName = args["branch_name"] as String? ?? "";
    final carName = args["car_name"] as String? ?? "";
    final service = args["service_type"] as String? ?? "";
    final scheduled = args["scheduled_date"] as DateTime?;

    return Scaffold(
      appBar: AppBar(title: const Text("Confirm Booking")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: <Widget>[
          Text("Review your booking", style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text(
            "Everything look right? Tap confirm to book.",
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
              boxShadow: AppTheme.cardShadow(context),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
              child: Column(
                children: <Widget>[
                  _ReviewRow(icon: Icons.place_rounded, label: "Branch", value: branchName, isFirst: true),
                  Divider(height: 1, indent: 60, color: Theme.of(context).colorScheme.outline),
                  _ReviewRow(icon: Icons.directions_car_rounded, label: "Car Model", value: carName),
                  Divider(height: 1, indent: 60, color: Theme.of(context).colorScheme.outline),
                  _ReviewRow(icon: Icons.build_rounded, label: "Service", value: "${_capService(service)} — duration may vary"),
                  Divider(height: 1, indent: 60, color: Theme.of(context).colorScheme.outline),
                  _ReviewRow(
                    icon: Icons.calendar_today_rounded,
                    label: "Date",
                    value: scheduled == null ? "—" : "${scheduled.day}/${scheduled.month}/${scheduled.year}",
                    isLast: true,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.22),
                width: 1,
              ),
            ),
            child: Row(
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.info_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Arrive 15 min early and bring your booking reference.",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Center(child: CircularProgressIndicator(color: AppTokens.primary))
          else ...<Widget>[
            AppButton(label: "Confirm Booking", onPressed: () => _confirm(args)),
            const SizedBox(height: 10),
            AppButton(
              label: "Change Details",
              variant: AppButtonVariant.ghost,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReviewRow extends StatelessWidget {
  const _ReviewRow({
    required this.icon,
    required this.label,
    required this.value,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, isFirst ? 18 : 14, 16, isLast ? 18 : 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTokens.primary.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTokens.primary, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(value, style: Theme.of(context).textTheme.titleSmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
