import "package:flutter/material.dart";
import "package:perodua_qms_mobile/models/booking.dart";
import "package:perodua_qms_mobile/models/branch.dart";
import "package:perodua_qms_mobile/models/queue_ticket.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/services/local_storage.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class QueueConfirmScreen extends StatefulWidget {
  const QueueConfirmScreen({super.key});

  @override
  State<QueueConfirmScreen> createState() => _QueueConfirmScreenState();
}

class _QueueConfirmScreenState extends State<QueueConfirmScreen> {
  Branch? _branch;
  Booking? _booking;
  int? _queueLength;
  bool _parsedArgs = false;
  bool _submitting = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_parsedArgs) return;
    _parsedArgs = true;
    final Object? raw = ModalRoute.of(context)?.settings.arguments;
    if (raw is Map<String, dynamic>) {
      final Object? b = raw["branch"];
      if (b is Branch) _branch = b;
      final Object? bk = raw["booking"];
      if (bk is Booking) _booking = bk;
    }
    if (_branch != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadQueueLength());
    }
  }

  Future<void> _loadQueueLength() async {
    if (_branch == null) return;
    try {
      final int n = await ApiService().getQueueLength(_branch!.id);
      if (!mounted) return;
      setState(() => _queueLength = n);
    } catch (_) {}
  }

  Future<void> _takeNumber() async {
    if (_branch == null) return;
    setState(() => _submitting = true);
    try {
      final QueueTicket ticket = await ApiService().takeQueueNumber(
        _branch!.id,
        bookingId: _booking?.id,
      );
      await LocalStorage.saveTicketId(ticket.id);
      if (!mounted) return;
      await Navigator.pushNamedAndRemoveUntil(
        context,
        "/queue/status",
        ModalRoute.withName("/main"),
        arguments: ticket,
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  static const Map<String, String> _carNames = <String, String>{
    "car-001": "Axia", "car-002": "Myvi", "car-003": "Bezza",
    "car-004": "Ativa", "car-005": "Aruz", "car-006": "Alza",
  };

  static String _serviceLabel(String t) =>
      t.isEmpty ? t : "${t[0].toUpperCase()}${t.substring(1)}";

  @override
  Widget build(BuildContext context) {
    final Branch? b = _branch;
    if (b == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Confirm Queue")),
        body: const Center(child: Text("Missing branch. Go back and pick one.")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Confirm Queue"),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                children: <Widget>[
                  Text(
                    "You are joining the queue at:",
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                  const SizedBox(height: 16),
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
                          _InfoRow(
                            icon: Icons.place_rounded,
                            label: "Branch",
                            value: b.name,
                            isFirst: true,
                          ),
                          Divider(height: 1, indent: 60, color: Theme.of(context).colorScheme.outline),
                          _InfoRow(
                            icon: Icons.people_outline_rounded,
                            label: "Currently waiting",
                            value: _queueLength == null
                                ? "Loading…"
                                : "$_queueLength people in queue",
                          ),
                          if (_booking != null) ...<Widget>[
                            Divider(height: 1, indent: 60, color: Theme.of(context).colorScheme.outline),
                            _InfoRow(
                              icon: Icons.event_note_rounded,
                              label: "Booking attached",
                              value: "${_serviceLabel(_booking!.serviceType)} · ${_carNames[_booking!.carModelId] ?? _booking!.carModelId}",
                              valueColor: Theme.of(context).colorScheme.primary,
                              isLast: true,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.20),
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
                            "Please stay nearby. Your ticket is for the counter queue only.",
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: _submitting
                  ? Container(
                      width: double.infinity,
                      height: AppTokens.buttonHeight,
                      decoration: BoxDecoration(
                        gradient: AppTokens.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                      ),
                      child: const Center(
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                        ),
                      ),
                    )
                  : Container(
                      width: double.infinity,
                      height: AppTokens.buttonHeight,
                      decoration: BoxDecoration(
                        gradient: AppTokens.primaryGradient,
                        borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                        boxShadow: AppTokens.primaryShadow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                        child: InkWell(
                          onTap: _takeNumber,
                          borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                          splashColor: Colors.white.withValues(alpha: 0.15),
                          child: const Center(
                            child: Text(
                              "Get My Number",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.isFirst = false,
    this.isLast = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        isFirst ? 18 : 14,
        16,
        isLast ? 18 : 14,
      ),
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
            child: Icon(icon, size: 18, color: AppTokens.primary),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: valueColor ?? Theme.of(context).colorScheme.onSurface,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
