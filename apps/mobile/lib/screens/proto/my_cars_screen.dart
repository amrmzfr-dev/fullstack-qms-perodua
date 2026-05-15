import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/proto/add_car_screen.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class MyCarsScreen extends StatelessWidget {
  const MyCarsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProtoPageHeader(
              title: "My Cars",
              subtitle: "3 registered vehicles",
              onBack: () => Navigator.pop(context),
              backLabel: "Profile",
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 24),
                children: <Widget>[
                  _CarCard(
                    plate: "WHV 6688",
                    model: "Perodua Myvi 1.5L AV · 2021",
                    primary: true,
                    last: "14 May",
                    mileage: "47,200 km",
                    next: "55,000 km",
                    nextAmber: true,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {},
                  ),
                  _CarCard(
                    plate: "VEY 5566",
                    model: "Perodua Ativa 1.0L AV · 2023",
                    pill: "Active",
                    pillBlue: true,
                    last: "2 Mar",
                    mileage: "18,400 km",
                    next: "25,000 km",
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {},
                  ),
                  _CarCard(
                    plate: "VGH 2211",
                    model: "Perodua Axia 1.0L G · 2019",
                    pill: "Due Soon",
                    pillAmber: true,
                    last: "Jan 2024",
                    mileage: "88,100 km",
                    mileageAmber: true,
                    next: "90,000 km",
                    nextAmber: true,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {},
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 40),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AddCarScreen()));
                      },
                      icon: Icon(Icons.add, color: ProtoTokens.textSecondary(b)),
                      label: Text("Add New Car", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textSecondary(b))),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: ProtoTokens.fieldOutline(b), width: 1.5),
                        backgroundColor: surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ProtoTokens.r16)),
                      ),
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

class _CarCard extends StatelessWidget {
  const _CarCard({
    required this.plate,
    required this.model,
    required this.last,
    required this.mileage,
    required this.next,
    required this.surface,
    required this.border,
    required this.b,
    required this.onTap,
    this.primary = false,
    this.pill,
    this.pillBlue = false,
    this.pillAmber = false,
    this.nextAmber = false,
    this.mileageAmber = false,
  });

  final String plate;
  final String model;
  final String last;
  final String mileage;
  final String next;
  final Color surface;
  final Color border;
  final Brightness b;
  final VoidCallback onTap;
  final bool primary;
  final String? pill;
  final bool pillBlue;
  final bool pillAmber;
  final bool nextAmber;
  final bool mileageAmber;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(ProtoTokens.r20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ProtoTokens.r20),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ProtoTokens.r20),
              border: Border.all(
                color: primary ? ProtoTokens.greenBorder.withValues(alpha: 0.55) : ProtoTokens.borderFor(b),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              plate,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 1,
                                color: ProtoTokens.textPrimary(b),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(model, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
                          ],
                        ),
                      ),
                      if (primary)
                        _SmallPill(icon: Icons.star_rounded, label: "Primary", green: true)
                      else if (pill != null)
                        _SmallPill(
                          label: pill!,
                          blue: pillBlue,
                          amber: pillAmber,
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    children: <Widget>[
                      Divider(height: 1, color: ProtoTokens.divider(b)),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(child: _Stat(label: "Last Service", value: last, b: b)),
                          _vLine(b),
                          Expanded(child: _Stat(label: "Mileage", value: mileage, b: b, valueGreen: !mileageAmber, valueAmber: mileageAmber)),
                          _vLine(b),
                          Expanded(child: _Stat(label: "Next Due", value: next, b: b, valueAmber: nextAmber)),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _vLine(Brightness b) => Container(width: 0.5, height: 36, color: ProtoTokens.divider(b));
}

class _SmallPill extends StatelessWidget {
  const _SmallPill({this.icon, required this.label, this.green = false, this.blue = false, this.amber = false});

  final IconData? icon;
  final String label;
  final bool green;
  final bool blue;
  final bool amber;

  @override
  Widget build(BuildContext context) {
    Color c = ProtoTokens.green;
    Color bg = ProtoTokens.greenBg;
    Color bd = ProtoTokens.greenBorder;
    if (blue) {
      c = ProtoTokens.blue;
      bg = ProtoTokens.blueBg;
      bd = ProtoTokens.blueBorder;
    } else if (amber) {
      c = ProtoTokens.amber;
      bg = ProtoTokens.amberBg;
      bd = ProtoTokens.amberBorder;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: bd.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: c),
            const SizedBox(width: 3),
          ],
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: c)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, required this.b, this.valueGreen = false, this.valueAmber = false});

  final String label;
  final String value;
  final Brightness b;
  final bool valueGreen;
  final bool valueAmber;

  @override
  Widget build(BuildContext context) {
    Color vc = ProtoTokens.textPrimary(b);
    if (valueGreen) vc = ProtoTokens.green;
    if (valueAmber) vc = ProtoTokens.amber;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 0.4, color: ProtoTokens.textMuted(b)),
          ),
          const SizedBox(height: 3),
          Text(value, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: vc)),
        ],
      ),
    );
  }
}
