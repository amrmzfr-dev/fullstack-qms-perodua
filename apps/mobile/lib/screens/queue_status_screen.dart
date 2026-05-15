import "dart:async";

import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:perodua_qms_mobile/models/queue_ticket.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/services/local_storage.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/status_chip.dart";

class QueueStatusScreen extends StatefulWidget {
  const QueueStatusScreen({super.key});

  @override
  State<QueueStatusScreen> createState() => _QueueStatusScreenState();
}

class _QueueStatusScreenState extends State<QueueStatusScreen>
    with SingleTickerProviderStateMixin {
  QueueTicket? _ticket;
  Timer? _timer;
  bool _loading = true;
  String? _error;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is QueueTicket) {
      setState(() {
        _ticket = args;
        _loading = false;
      });
      _startPolling();
      return;
    }
    final String? id = await LocalStorage.getTicketId();
    if (id == null) {
      setState(() {
        _error = "No active ticket on this device.";
        _loading = false;
      });
      return;
    }
    await _refresh(id);
    _startPolling();
  }

  void _startPolling() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (_) async {
      final QueueTicket? t = _ticket;
      if (t == null || t.status != "waiting") return;
      await _refresh(t.id);
    });
  }

  Future<void> _refresh([String? id]) async {
    final String? ticketId = id ?? _ticket?.id;
    if (ticketId == null) return;
    try {
      final QueueTicket t = await ApiService().getTicketStatus(ticketId);
      if (!mounted) return;
      setState(() {
        _ticket = t;
        _error = null;
        _loading = false;
      });
      if (t.status != "waiting") _timer?.cancel();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  String _formatTime(DateTime d) {
    final int h = d.toLocal().hour;
    final int m = d.toLocal().minute;
    final String suffix = h >= 12 ? "PM" : "AM";
    final int h12 = h % 12 == 0 ? 12 : h % 12;
    return "$h12:${m.toString().padLeft(2, "0")} $suffix";
  }

  static const Map<String, String> _branchNames = <String, String>{
    "branch-001": "Perodua Shah Alam",
    "branch-002": "Perodua Petaling Jaya",
    "branch-003": "Perodua Klang",
    "branch-004": "Perodua Cheras",
    "branch-005": "Perodua Johor Bahru",
    "branch-006": "Perodua Penang",
  };

  @override
  Widget build(BuildContext context) {
    final QueueTicket? t = _ticket;

    if (t != null && t.status == "serving") {
      SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ));
      return _ServingScaffold(ticket: t, pulse: _pulse, onDone: _onDone);
    }

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ));

    return Scaffold(
      appBar: AppBar(
        title: const Text("Queue Status"),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: _buildBody(t),
    );
  }

  Future<void> _onDone() async {
    await LocalStorage.clear();
    if (!mounted) return;
    Navigator.of(context).popUntil((Route<dynamic> r) => r.isFirst);
  }

  Widget _buildBody(QueueTicket? t) {
    if (_loading && t == null) {
      return const Center(child: CircularProgressIndicator(color: AppTokens.primary));
    }
    if (_error != null && t == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppTokens.statusCancelled.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_outline_rounded, size: 36, color: AppTokens.statusCancelled),
              ),
              const SizedBox(height: 16),
              Text(_error!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      );
    }
    if (t == null) return const SizedBox.shrink();
    if (t.status == "completed") return _buildCompleted(t);
    return _buildWaiting(t);
  }

  Widget _buildWaiting(QueueTicket t) {
    final int ahead = t.position;
    final int mins = ahead * 5;
    final String branchName = _branchNames[t.branchId] ?? t.branchId;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
      children: <Widget>[
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
            boxShadow: AppTheme.cardShadow(context),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
            child: Column(
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(gradient: AppTokens.primaryGradient),
                  child: Stack(
                    children: <Widget>[
                      Positioned(
                        right: -20,
                        top: -20,
                        child: Container(
                          width: 70,
                          height: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withValues(alpha: 0.10),
                          ),
                        ),
                      ),
                      const Center(
                        child: Text(
                          "COUNTER QUEUE",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
                  child: Column(
                    children: <Widget>[
                      Container(
                        width: 130,
                        height: 130,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTokens.primary.withValues(alpha: 0.07),
                          border: Border.all(
                            color: AppTokens.primary.withValues(alpha: 0.18),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            t.ticketNumber,
                            style: const TextStyle(
                              fontSize: 46,
                              fontWeight: FontWeight.w800,
                              color: AppTokens.primary,
                              letterSpacing: 1,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      StatusChip(status: t.status),
                      const SizedBox(height: 24),
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            _StatItem(
                              icon: Icons.people_outline_rounded,
                              label: ahead == 0 ? "Next up!" : "$ahead ahead",
                              color: AppTokens.statusWaiting,
                            ),
                            Container(
                              width: 1,
                              height: 36,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            _StatItem(
                              icon: Icons.timer_outlined,
                              label: ahead == 0 ? "Almost!" : "~$mins min",
                              color: AppTokens.statusWaiting,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            boxShadow: AppTheme.cardShadow(context),
          ),
          child: Row(
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppTokens.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.place_rounded, size: 16, color: AppTokens.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  branchName,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                ),
              ),
              Text(
                "Taken ${_formatTime(t.registeredAt)}",
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.sync_rounded, size: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 5),
            Text(
              "Auto-refreshes every 10 seconds",
              style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 11),
            ),
          ],
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => _refresh(),
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text("Refresh now"),
          style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  Widget _buildCompleted(QueueTicket t) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF34C759), Color(0xFF1A9E3F)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF34C759).withValues(alpha: 0.38),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Icon(Icons.check_rounded, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            "Service Complete",
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            "Thank you for choosing Perodua.",
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          Opacity(
            opacity: 1.0,
            child: Container(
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
                  onTap: _onDone,
                  borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                  child: const Center(
                    child: Text(
                      "Done",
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
    );
  }
}

class _ServingScaffold extends StatelessWidget {
  const _ServingScaffold({
    required this.ticket,
    required this.pulse,
    required this.onDone,
  });

  final QueueTicket ticket;
  final AnimationController pulse;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF34C759), Color(0xFF1A9E3F)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const SizedBox(height: 48),
                ScaleTransition(
                  scale: Tween<double>(begin: 1.0, end: 1.08).animate(
                    CurvedAnimation(parent: pulse, curve: Curves.easeInOut),
                  ),
                  child: Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.22),
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 42,
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                const Text(
                  "It's Your Turn!",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  "Please proceed to the service bay",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.75),
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 32),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.20),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    ticket.ticketNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 72,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2,
                      height: 1,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    ticket.bayId != null
                        ? "Please proceed to Bay ${ticket.bayId}"
                        : "Please proceed to the counter",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                if (ticket.calledAt != null) ...<Widget>[
                  const SizedBox(height: 12),
                  Text(
                    "Called at ${_fmt(ticket.calledAt!)}",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 13,
                    ),
                  ),
                ],
                const Spacer(),
                GestureDetector(
                  onTap: onDone,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
                    ),
                    child: const Text(
                      "Done",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _fmt(DateTime d) {
    final int h = d.toLocal().hour;
    final int m = d.toLocal().minute;
    final String suffix = h >= 12 ? "PM" : "AM";
    final int h12 = h % 12 == 0 ? 12 : h % 12;
    return "$h12:${m.toString().padLeft(2, "0")} $suffix";
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({required this.icon, required this.label, required this.color});

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
