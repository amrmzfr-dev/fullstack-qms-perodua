import "package:flutter/foundation.dart" show kIsWeb;
import "package:flutter/material.dart";
import "package:geolocator/geolocator.dart";
import "package:perodua_qms_mobile/models/booking.dart";
import "package:perodua_qms_mobile/models/branch.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/services/local_storage.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

class LocationDetectScreen extends StatefulWidget {
  const LocationDetectScreen({super.key});

  @override
  State<LocationDetectScreen> createState() => _LocationDetectScreenState();
}

enum _DetectPhase { detecting, ready, denied }

class _LocationDetectScreenState extends State<LocationDetectScreen>
    with SingleTickerProviderStateMixin {
  _DetectPhase _phase = _DetectPhase.detecting;
  Branch? _branch;
  Booking? _todayBooking;
  String? _error;
  late final AnimationController _pulseCtrl;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    setState(() {
      _phase = _DetectPhase.detecting;
      _error = null;
    });
    final String device = await LocalStorage.getOrCreateDeviceToken();
    final Future<Booking?> todayFut = ApiService().getTodayBooking(device);
    try {
      Branch branch;
      if (kIsWeb) {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        branch = await ApiService().getNearestBranch(0, 0);
      } else {
        LocationPermission perm = await Geolocator.checkPermission();
        if (perm == LocationPermission.denied) {
          perm = await Geolocator.requestPermission();
        }
        if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
          final Booking? today = await todayFut;
          if (!mounted) return;
          setState(() {
            _phase = _DetectPhase.denied;
            _todayBooking = today;
            _error = "Location permission denied.";
          });
          return;
        }
        final Position pos = await Geolocator.getCurrentPosition();
        branch = await ApiService().getNearestBranch(pos.latitude, pos.longitude);
      }
      final Booking? today = await todayFut;
      if (!mounted) return;
      _pulseCtrl.stop();
      setState(() {
        _branch = branch;
        _todayBooking = today;
        _phase = _DetectPhase.ready;
      });
    } catch (e) {
      final Booking? today = await todayFut;
      if (!mounted) return;
      setState(() {
        _phase = _DetectPhase.denied;
        _todayBooking = today;
        _error = e.toString();
      });
    }
  }

  void _goConfirm(Branch b) {
    Navigator.pushNamed(
      context,
      "/queue/confirm",
      arguments: <String, dynamic>{"branch": b, "booking": _todayBooking},
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Take Queue Number"),
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        child: _buildPhase(),
      ),
    );
  }

  Widget _buildPhase() {
    switch (_phase) {
      case _DetectPhase.detecting:
        return _buildDetecting();
      case _DetectPhase.ready:
        return _buildReady();
      case _DetectPhase.denied:
        return _buildDenied();
    }
  }

  Widget _buildDetecting() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        const Spacer(),
        _PulseWidget(controller: _pulseCtrl),
        const SizedBox(height: 32),
        Text(
          "Finding your location…",
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          "We'll detect the nearest Perodua service centre",
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        const Spacer(),
      ],
    );
  }

  Widget _buildReady() {
    final Branch b = _branch!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 8),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
                  decoration: BoxDecoration(gradient: AppTokens.queueGradient),
                  child: Row(
                    children: <Widget>[
                      const Icon(Icons.my_location_rounded, color: Colors.white, size: 15),
                      const SizedBox(width: 8),
                      Text(
                        "Nearest branch detected",
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.92),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: <Widget>[
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppTokens.primary.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(Icons.place_rounded, color: AppTokens.primary, size: 26),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(b.name, style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 3),
                            Text(
                              "${b.address}, ${b.state}",
                              style: Theme.of(context).textTheme.bodySmall,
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
        if (_todayBooking != null) ...<Widget>[
          const SizedBox(height: 12),
          _BookingAttachedCard(booking: _todayBooking!),
        ],
        const Spacer(),
        Container(
          width: double.infinity,
          height: AppTokens.buttonHeight,
          decoration: BoxDecoration(
            gradient: AppTokens.queueGradient,
            borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
            boxShadow: AppTokens.queueShadow,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
            child: InkWell(
              onTap: () => _goConfirm(b),
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
              splashColor: Colors.white.withValues(alpha: 0.15),
              child: const Center(
                child: Text(
                  "Take Queue Number",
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
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 44,
          child: TextButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                "/queue/select-branch",
                arguments: <String, dynamic>{"booking": _todayBooking},
              );
            },
            child: const Text("Choose a different branch"),
          ),
        ),
      ],
    );
  }

  Widget _buildDenied() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        const SizedBox(height: 48),
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.outline,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.location_off_outlined, size: 38, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 20),
        Text(
          "Could not detect location",
          style: Theme.of(context).textTheme.titleLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          _error ?? "Please choose your branch manually.",
          style: Theme.of(context).textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
        if (_todayBooking != null) ...<Widget>[
          const SizedBox(height: 20),
          _BookingAttachedCard(booking: _todayBooking!),
        ],
        const Spacer(),
        Container(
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
              onTap: () {
                Navigator.pushNamed(
                  context,
                  "/queue/select-branch",
                  arguments: <String, dynamic>{"booking": _todayBooking},
                );
              },
              borderRadius: BorderRadius.circular(AppTokens.borderRadiusButton),
              child: const Center(
                child: Text(
                  "Choose Branch",
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: _bootstrap,
          child: const Text("Try again"),
        ),
      ],
    );
  }
}

class _BookingAttachedCard extends StatelessWidget {
  const _BookingAttachedCard({required this.booking});
  final Booking booking;

  static const Map<String, String> _carNames = <String, String>{
    "car-001": "Axia", "car-002": "Myvi", "car-003": "Bezza",
    "car-004": "Ativa", "car-005": "Aruz", "car-006": "Alza",
  };

  @override
  Widget build(BuildContext context) {
    final String ref = booking.id.length >= 8 ? booking.id.substring(0, 8) : booking.id;
    final String car = _carNames[booking.carModelId] ?? booking.carModelId;
    final String service = booking.serviceType.isEmpty
        ? booking.serviceType
        : "${booking.serviceType[0].toUpperCase()}${booking.serviceType.substring(1)}";
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppTokens.queueGradient,
        borderRadius: BorderRadius.circular(14),
        boxShadow: AppTokens.queueShadow,
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.event_note_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  "Booking attached",
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  "$service · $car · Ref #$ref",
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PulseWidget extends StatelessWidget {
  const _PulseWidget({required this.controller});
  final AnimationController controller;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          AnimatedBuilder(
            animation: controller,
            builder: (BuildContext ctx, _) {
              final double t1 = controller.value;
              return Transform.scale(
                scale: 1.0 + t1 * 2.0,
                child: Opacity(
                  opacity: (1.0 - t1) * 0.28,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTokens.primary,
                    ),
                  ),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: controller,
            builder: (BuildContext ctx, _) {
              final double t2 = (controller.value + 0.5) % 1.0;
              return Transform.scale(
                scale: 1.0 + t2 * 2.0,
                child: Opacity(
                  opacity: (1.0 - t2) * 0.28,
                  child: Container(
                    width: 70,
                    height: 70,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTokens.primary,
                    ),
                  ),
                ),
              );
            },
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AppTokens.primaryGradient,
              shape: BoxShape.circle,
              boxShadow: AppTokens.primaryShadow,
            ),
            child: const Icon(Icons.my_location_rounded, color: Colors.white, size: 34),
          ),
        ],
      ),
    );
  }
}
