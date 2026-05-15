import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/proto/branch_choose_screen.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class AppointmentScreen extends StatefulWidget {
  const AppointmentScreen({super.key});

  @override
  State<AppointmentScreen> createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends State<AppointmentScreen> {
  int _type = 0;
  int _dateSel = 1;
  int _slot = 2;

  static const List<_Svc> _types = <_Svc>[
    _Svc(Icons.build_outlined, "Full Service", "All-in maintenance"),
    _Svc(Icons.opacity_outlined, "Oil Change", "Engine oil & filter"),
    _Svc(Icons.disc_full_outlined, "Brake Check", "Pads & rotors"),
    _Svc(Icons.settings_backup_restore_outlined, "Tyre Service", "Rotation & balance"),
  ];

  static const List<String> _slotLabels = <String>[
    "8:00 AM",
    "8:30 AM",
    "9:00 AM",
    "9:30 AM",
    "10:00 AM",
    "10:30 AM",
    "11:00 AM",
    "11:30 AM",
    "12:00 PM",
  ];

  Widget _serviceTypeTile(Brightness b, Color surface, int i) {
    final _Svc t = _types[i];
    final bool on = _type == i;
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(ProtoTokens.r16),
      child: InkWell(
        onTap: () => setState(() => _type = i),
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ProtoTokens.r16),
            border: Border.all(color: on ? ProtoTokens.greenBorder.withValues(alpha: 0.6) : ProtoTokens.borderFor(b)),
            color: on ? ProtoTokens.greenBg.withValues(alpha: 0.35) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(t.icon, size: 22, color: on ? ProtoTokens.green : ProtoTokens.textSecondary(b)),
              const SizedBox(height: 6),
              Text(t.title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
              const SizedBox(height: 2),
              Text(t.sub, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
            ],
          ),
        ),
      ),
    );
  }

  Widget _slotTile(Brightness b, Color surface, int i) {
    final bool busy = i == 0 || i == 1 || i == 5 || i == 8;
    final bool on = _slot == i && !busy;
    return InkWell(
      onTap: busy ? null : () => setState(() => _slot = i),
      borderRadius: BorderRadius.circular(ProtoTokens.r12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: busy ? surface.withValues(alpha: 0.5) : on ? ProtoTokens.greenBg : surface,
          borderRadius: BorderRadius.circular(ProtoTokens.r12),
          border: Border.all(
            color: on ? ProtoTokens.greenBorder.withValues(alpha: 0.6) : ProtoTokens.fieldOutline(b),
          ),
        ),
        child: Text(
          _slotLabels[i],
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: busy
                ? ProtoTokens.textMuted(b).withValues(alpha: 0.35)
                : on
                    ? ProtoTokens.green
                    : ProtoTokens.textSecondary(b),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProtoPageHeader(
              title: "E-Appointment",
              subtitle: "Book a service slot in advance",
              onBack: () => Navigator.pop(context),
              backLabel: "Home",
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  const ProtoSectionLabel("Service Type"),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_serviceTypeTile(b, surface, 0)],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_serviceTypeTile(b, surface, 1)],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_serviceTypeTile(b, surface, 2)],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_serviceTypeTile(b, surface, 3)],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const ProtoSectionLabel("Select Branch"),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                    child: Material(
                      color: surface,
                      borderRadius: BorderRadius.circular(ProtoTokens.r12),
                      child: InkWell(
                        onTap: () async {
                          await Navigator.push<void>(
                            context,
                            MaterialPageRoute<void>(builder: (_) => const BranchChooseScreen()),
                          );
                          if (mounted) setState(() {});
                        },
                        borderRadius: BorderRadius.circular(ProtoTokens.r12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(ProtoTokens.r12),
                            border: Border.all(color: ProtoTokens.borderFor(b)),
                          ),
                          child: Row(
                            children: <Widget>[
                              Icon(Icons.location_on_outlined, color: ProtoTokens.green, size: 18),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text("SC Cyberjaya", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                                    Text("Persiaran APEC, Cyberjaya", style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                                  ],
                                ),
                              ),
                              Icon(Icons.chevron_right_rounded, color: ProtoTokens.textMuted(b)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const ProtoSectionLabel("Select Date"),
                  SizedBox(
                    height: 72,
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      scrollDirection: Axis.horizontal,
                      itemCount: 6,
                      separatorBuilder: (_, __) => const SizedBox(width: 6),
                      itemBuilder: (BuildContext context, int i) {
                        const List<String> days = <String>["Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
                        const List<String> nums = <String>["19", "20", "21", "22", "23", "24"];
                        final bool on = _dateSel == i;
                        return InkWell(
                          onTap: () => setState(() => _dateSel = i),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 44,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: on ? ProtoTokens.green : surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: on ? ProtoTokens.green : ProtoTokens.borderFor(b)),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  days[i],
                                  style: TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w700,
                                    color: on ? ProtoTokens.onGreenButton.withValues(alpha: 0.7) : ProtoTokens.textMuted(b),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  nums[i],
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: on ? ProtoTokens.onGreenButton : ProtoTokens.textPrimary(b),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  const ProtoSectionLabel("Available Slots"),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 0)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 1)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 2)],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 3)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 4)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 5)],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 6)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 7)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_slotTile(b, surface, 8)],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const ProtoSectionLabel("Summary"),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 16),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(ProtoTokens.r16),
                        border: Border.all(color: ProtoTokens.borderFor(b)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: <Widget>[
                            _SumRow(left: "Service", right: _types[_type].title, b: b),
                            _SumRow(left: "Branch", right: "SC Cyberjaya", b: b),
                            _SumRow(left: "Date & Time", right: "Tue 20 May · 9:00 AM", b: b),
                            _SumRow(left: "Vehicle", right: "Myvi 1.5 · WHV 6688", b: b, showDivider: false),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                    child: ProtoPrimaryButton(
                      label: "Confirm Booking",
                      onPressed: () => Navigator.pushNamed(context, "/booking/branch"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Svc {
  const _Svc(this.icon, this.title, this.sub);
  final IconData icon;
  final String title;
  final String sub;
}

class _SumRow extends StatelessWidget {
  const _SumRow({required this.left, required this.right, required this.b, this.showDivider = true});

  final String left;
  final String right;
  final Brightness b;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(left, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
              Text(right, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: ProtoTokens.divider(b)),
      ],
    );
  }
}
