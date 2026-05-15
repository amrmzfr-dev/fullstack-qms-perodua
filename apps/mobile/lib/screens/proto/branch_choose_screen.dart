import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class BranchChooseScreen extends StatefulWidget {
  const BranchChooseScreen({super.key});

  @override
  State<BranchChooseScreen> createState() => _BranchChooseScreenState();
}

class _BranchChooseScreenState extends State<BranchChooseScreen> {
  int _selected = 0;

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
              title: "Choose Branch",
              subtitle: "Tap a branch to select",
              onBack: () => Navigator.pop(context),
              backLabel: "Appointment",
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(ProtoTokens.r20),
                      child: SizedBox(
                        height: 200,
                        child: LayoutBuilder(
                          builder: (BuildContext context, BoxConstraints cons) {
                            final double w = cons.maxWidth;
                            return Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                CustomPaint(painter: _MapPainter(b: b)),
                                Positioned(
                                  left: w * 0.32,
                                  top: 40,
                                  child: _MapPin(label: "SC Cyberjaya", code: "SC", active: _selected == 0, onTap: () => setState(() => _selected = 0)),
                                ),
                                Positioned(
                                  left: w * 0.55,
                                  top: 88,
                                  child: _MapPin(label: "PJ Utama", code: "PJ", active: _selected == 1, onTap: () => setState(() => _selected = 1)),
                                ),
                                Positioned(
                                  left: w * 0.18,
                                  top: 104,
                                  child: _MapPin(label: "Subang", code: "SJ", active: _selected == 2, onTap: () => setState(() => _selected = 2)),
                                ),
                                Positioned(
                                  right: 12,
                                  bottom: 12,
                                  child: Material(
                                    color: ProtoTokens.bg3,
                                    borderRadius: BorderRadius.circular(10),
                                    child: InkWell(
                                      onTap: () {},
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: ProtoTokens.fieldOutline(b)),
                                        ),
                                        child: Icon(Icons.my_location_outlined, size: 16, color: ProtoTokens.blue),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: TextField(
                      style: TextStyle(fontSize: 13, color: ProtoTokens.textPrimary(b)),
                      decoration: InputDecoration(
                        hintText: "Search branch...",
                        prefixIcon: Icon(Icons.search, color: ProtoTokens.textMuted(b)),
                        filled: true,
                        fillColor: surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(ProtoTokens.r12),
                          borderSide: BorderSide(color: ProtoTokens.fieldOutline(b)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(ProtoTokens.r12),
                          borderSide: BorderSide(color: ProtoTokens.fieldOutline(b)),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _BranchTile(
                    name: "SC Cyberjaya",
                    badgeNearest: true,
                    info: "Persiaran APEC · Open until 6PM",
                    waitBadge: "Low wait",
                    waitBadgeGreen: true,
                    km: "1.2 km",
                    wait: "~12 min wait",
                    selected: _selected == 0,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {
                      setState(() => _selected = 0);
                      Navigator.pop(context);
                    },
                  ),
                  _BranchTile(
                    name: "PJ Utama SC",
                    info: "PJ Utama · Open until 6PM",
                    waitBadge: "Moderate",
                    waitBadgeAmber: true,
                    km: "8.4 km",
                    wait: "~28 min wait",
                    selected: _selected == 1,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {
                      setState(() => _selected = 1);
                      Navigator.pop(context);
                    },
                  ),
                  _BranchTile(
                    name: "Subang SC",
                    info: "Subang Jaya · Open until 5PM",
                    waitBadge: "High wait",
                    waitBadgeRed: true,
                    km: "11.7 km",
                    wait: "~45 min wait",
                    selected: _selected == 2,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {
                      setState(() => _selected = 2);
                      Navigator.pop(context);
                    },
                  ),
                  _BranchTile(
                    name: "Shah Alam SC",
                    info: "Shah Alam · Open until 6PM",
                    waitBadge: "Low wait",
                    waitBadgeGreen: true,
                    km: "18.2 km",
                    wait: "~8 min wait",
                    selected: _selected == 3,
                    surface: surface,
                    border: border,
                    b: b,
                    onTap: () {
                      setState(() => _selected = 3);
                      Navigator.pop(context);
                    },
                    showBorder: false,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  _MapPainter({required this.b});

  final Brightness b;

  @override
  void paint(Canvas canvas, Size size) {
    final Color base = ProtoTokens.surface(b);
    canvas.drawRect(Offset.zero & size, Paint()..color = base);
    final Paint grid = Paint()
      ..color = ProtoTokens.textMuted(b).withValues(alpha: 0.06)
      ..strokeWidth = 0.5;
    for (double x = 0; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), grid);
    }
    for (double y = 0; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter oldDelegate) => oldDelegate.b != b;
}

class _MapPin extends StatelessWidget {
  const _MapPin({required this.label, required this.code, required this.active, required this.onTap});

  final String label;
  final String code;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active ? ProtoTokens.green : ProtoTokens.bg4,
              border: active ? null : Border.all(color: ProtoTokens.fieldOutline(Theme.of(context).brightness)),
              boxShadow: active ? <BoxShadow>[BoxShadow(color: ProtoTokens.green.withValues(alpha: 0.35), blurRadius: 12, offset: const Offset(0, 4))] : null,
            ),
            child: Text(
              code,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: active ? ProtoTokens.onGreenButton : ProtoTokens.textSecondary(Theme.of(context).brightness),
              ),
            ),
          ),
          const SizedBox(height: 3),
          Text(label, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: ProtoTokens.textSecondary(Theme.of(context).brightness))),
        ],
      ),
    );
  }
}

class _BranchTile extends StatelessWidget {
  const _BranchTile({
    required this.name,
    required this.info,
    required this.km,
    required this.wait,
    required this.selected,
    required this.surface,
    required this.border,
    required this.b,
    required this.onTap,
    this.badgeNearest = false,
    this.waitBadge = "",
    this.waitBadgeGreen = false,
    this.waitBadgeAmber = false,
    this.waitBadgeRed = false,
    this.showBorder = true,
  });

  final String name;
  final String info;
  final String km;
  final String wait;
  final bool selected;
  final Color surface;
  final Color border;
  final Brightness b;
  final VoidCallback onTap;
  final bool badgeNearest;
  final String waitBadge;
  final bool waitBadgeGreen;
  final bool waitBadgeAmber;
  final bool waitBadgeRed;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    Color wbBg = ProtoTokens.bg3;
    Color wbFg = ProtoTokens.textSecondary(b);
    if (waitBadgeGreen) {
      wbBg = ProtoTokens.greenBg;
      wbFg = ProtoTokens.green;
    } else if (waitBadgeAmber) {
      wbBg = ProtoTokens.amberBg;
      wbFg = ProtoTokens.amber;
    } else if (waitBadgeRed) {
      wbBg = ProtoTokens.redBg;
      wbFg = ProtoTokens.red;
    }
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            border: showBorder ? Border(bottom: BorderSide(color: ProtoTokens.divider(b))) : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: selected ? ProtoTokens.greenBg : ProtoTokens.bg3,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: selected ? ProtoTokens.greenBorder.withValues(alpha: 0.5) : ProtoTokens.borderFor(b)),
                ),
                child: Icon(Icons.store_mall_directory_outlined, size: 18, color: selected ? ProtoTokens.green : ProtoTokens.textSecondary(b)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                        ),
                        if (badgeNearest) ...<Widget>[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: ProtoTokens.greenBg,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.35)),
                            ),
                            child: const Text("Nearest", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ProtoTokens.green)),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(info, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                    if (waitBadge.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: wbBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: wbFg.withValues(alpha: 0.25)),
                        ),
                        child: Text(waitBadge, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: wbFg)),
                      ),
                    ],
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(km, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                  const SizedBox(height: 2),
                  Text(wait, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
