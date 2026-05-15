import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:perodua_qms_mobile/models/booking.dart";
import "package:perodua_qms_mobile/models/queue_ticket.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/services/local_storage.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _ticketId;
  String? _bookingId;
  String? _bookingSummary;
  Booking? _todayBooking;
  QueueTicket? _ticketPreview;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final String? ticket = await LocalStorage.getTicketId();
      final String? booking = await LocalStorage.getBookingId();
      final String? summary = await LocalStorage.getBookingSummary();
      final String device = await LocalStorage.getOrCreateDeviceToken();
      final Booking? today = await ApiService().getTodayBooking(device);
      QueueTicket? preview;
      if (ticket != null) {
        preview = await ApiService().getTicketStatus(ticket);
      }
      if (!mounted) return;
      setState(() {
        _ticketId = ticket;
        _bookingId = booking;
        _bookingSummary = summary;
        _todayBooking = today;
        _ticketPreview = preview;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  Future<void> _checkIn() async {
    if (_bookingId == null) return;
    try {
      final String device = await LocalStorage.getOrCreateDeviceToken();
      final QueueTicket ticket = await ApiService().checkIn(_bookingId!, device);
      await LocalStorage.saveTicketId(ticket.id);
      if (!mounted) return;
      await Navigator.pushNamed(context, "/queue/status", arguments: ticket);
      _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  bool get _hasActiveTicket => _ticketId != null;

  bool get _hasBookingBanner {
    if (_hasActiveTicket) return false;
    return _bookingId != null || _bookingSummary != null || _todayBooking != null;
  }

  Color _ticketStatusColor() {
    return _ticketPreview?.status == "serving"
        ? AppTokens.statusServing
        : AppTokens.statusWaiting;
  }

  String _dateLabel() {
    final now = DateTime.now();
    const weekdays = <String>["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    const months = <String>["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    return "${weekdays[now.weekday - 1]}, ${now.day} ${months[now.month]} ${now.year}";
  }

  @override
  Widget build(BuildContext context) {
    final double topPad = MediaQuery.of(context).padding.top;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _load,
        color: AppTokens.primary,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(child: _buildHeader(topPad)),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  if (_loading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(child: CircularProgressIndicator(color: AppTokens.primary)),
                    )
                  else ...<Widget>[
                    if (_hasActiveTicket) ...<Widget>[
                      _ActiveTicketBanner(
                        ticket: _ticketPreview,
                        ticketId: _ticketId!,
                        statusColor: _ticketStatusColor(),
                        onTap: () async {
                          await Navigator.pushNamed(context, "/queue/status");
                          _load();
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                    if (_hasBookingBanner) ...<Widget>[
                      _BookingBanner(
                        booking: _todayBooking,
                        summary: _bookingSummary,
                        bookingId: _bookingId,
                        onCheckIn: _checkIn,
                      ),
                      const SizedBox(height: 14),
                    ],
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        "Quick Actions",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                      ),
                    ),
                    _FeatureCard(
                      gradient: AppTokens.primaryGradient,
                      shadow: AppTokens.primaryShadow,
                      icon: Icons.calendar_month_rounded,
                      title: "Book a Service",
                      subtitle: "Schedule your next visit in advance",
                      onTap: () => Navigator.pushNamed(context, "/booking/branch"),
                    ),
                    const SizedBox(height: 14),
                    _FeatureCard(
                      gradient: AppTokens.queueGradient,
                      shadow: AppTokens.queueShadow,
                      icon: Icons.pin_drop_rounded,
                      title: "Take Queue Number",
                      subtitle: "You're at the centre — get in line now",
                      onTap: () => Navigator.pushNamed(context, "/queue/detecting"),
                    ),
                  ],
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(double topPad) {
    return ClipPath(
      clipper: _HeaderClipper(),
      child: Container(
        decoration: BoxDecoration(gradient: AppTokens.primaryGradient),
        padding: EdgeInsets.fromLTRB(24, topPad + 24, 24, 60),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -50,
              top: -50,
              child: _DecoCircle(size: 200, opacity: 0.09),
            ),
            Positioned(
              right: 50,
              bottom: 10,
              child: _DecoCircle(size: 110, opacity: 0.06),
            ),
            Positioned(
              left: -30,
              bottom: -20,
              child: _DecoCircle(size: 130, opacity: 0.05),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: const Icon(Icons.directions_car_rounded, color: Colors.white, size: 22),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.notifications_none_rounded,
                        color: Colors.white.withValues(alpha: 0.85),
                        size: 20,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                const Text(
                  "Perodua Service",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Queue & Booking",
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.72),
                    fontSize: 17,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.calendar_today_rounded, size: 12, color: Colors.white.withValues(alpha: 0.85)),
                      const SizedBox(width: 6),
                      Text(
                        _dateLabel(),
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()
      ..lineTo(0, size.height - 38)
      ..quadraticBezierTo(size.width * 0.5, size.height + 20, size.width, size.height - 38)
      ..lineTo(size.width, 0)
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _DecoCircle extends StatelessWidget {
  const _DecoCircle({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.gradient,
    required this.shadow,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final LinearGradient gradient;
  final List<BoxShadow> shadow;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 118,
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          boxShadow: shadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          child: Stack(
            children: <Widget>[
              Positioned(
                right: -28,
                top: -28,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.10),
                  ),
                ),
              ),
              Positioned(
                right: 28,
                bottom: -22,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.06),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 18, 0),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            subtitle,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.75),
                              fontSize: 13,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                      child: Icon(icon, color: Colors.white, size: 26),
                    ),
                  ],
                ),
              ),
              Positioned(
                bottom: 14,
                right: 16,
                child: Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.white.withValues(alpha: 0.55),
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActiveTicketBanner extends StatelessWidget {
  const _ActiveTicketBanner({
    required this.ticket,
    required this.ticketId,
    required this.statusColor,
    required this.onTap,
  });

  final QueueTicket? ticket;
  final String ticketId;
  final Color statusColor;
  final VoidCallback onTap;

  String get _statusLine {
    final QueueTicket? t = ticket;
    if (t == null) return "Tap to check status";
    if (t.status == "serving") return "It's your turn!";
    if (t.status == "completed") return "Service complete";
    return "${t.position} people ahead  ·  Est. ${t.position * 5} min";
  }

  String get _number => ticket?.ticketNumber ?? "—";

  @override
  Widget build(BuildContext context) {
    final bool isServing = ticket?.status == "serving";
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          boxShadow: AppTheme.cardShadow(context),
          border: Border.all(color: statusColor.withValues(alpha: 0.22), width: 1.5),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
          child: Row(
            children: <Widget>[
              Container(
                width: 80,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.10)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      _number,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 36,
                      height: 2,
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.4),
                        borderRadius: BorderRadius.circular(1),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 12, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: statusColor,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            isServing ? "Serving Now" : "Active Queue Ticket",
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _statusLine,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: 14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "View",
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookingBanner extends StatelessWidget {
  const _BookingBanner({
    required this.booking,
    required this.summary,
    required this.bookingId,
    required this.onCheckIn,
  });

  final Booking? booking;
  final String? summary;
  final String? bookingId;
  final VoidCallback onCheckIn;

  String get _line {
    if (summary != null && summary!.isNotEmpty) return summary!;
    if (booking != null) return "${booking!.serviceType} service · Today";
    return "Saved booking on device";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E72D4), Color(0xFF0D47A1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
        boxShadow: AppTokens.queueShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.borderRadiusCard),
        child: Stack(
          children: <Widget>[
            Positioned(
              right: -20,
              top: -20,
              child: Container(
                width: 110,
                height: 110,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.event_note_rounded, size: 16, color: Colors.white),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Today's Booking",
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _line,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  if (bookingId != null) ...<Widget>[
                    const SizedBox(height: 14),
                    GestureDetector(
                      onTap: onCheckIn,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          "Check In Now",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF0D47A1),
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
