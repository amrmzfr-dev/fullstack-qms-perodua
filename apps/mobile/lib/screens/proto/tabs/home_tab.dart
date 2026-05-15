import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";

class ProtoHomeTab extends StatelessWidget {
  const ProtoHomeTab({super.key});

  static String _greet() {
    final int h = DateTime.now().hour;
    if (h < 12) return "Good Morning";
    if (h < 17) return "Good Afternoon";
    return "Good Evening";
  }

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: <Widget>[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _greet().toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: ProtoTokens.textMuted(b),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Ahmad Faris",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.8,
                              color: ProtoTokens.textPrimary(b),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        Material(
                          color: ProtoTokens.greenBg,
                          borderRadius: BorderRadius.circular(14),
                          child: InkWell(
                            onTap: () => Navigator.pushNamed(context, "/notifications"),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.5)),
                              ),
                              child: Text("AF", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ProtoTokens.green)),
                            ),
                          ),
                        ),
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: ProtoTokens.red,
                              shape: BoxShape.circle,
                              border: Border.all(color: bg, width: 1.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 22),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        ProtoTokens.green.withValues(alpha: 0.12),
                        ProtoTokens.green.withValues(alpha: 0.04),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(ProtoTokens.r20),
                    border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.5)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    "YOUR QUEUE",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1,
                                      color: ProtoTokens.green,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Q47",
                                    style: TextStyle(
                                      fontSize: 52,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: -4,
                                      height: 1,
                                      color: ProtoTokens.textPrimary(b),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "3 customers ahead",
                                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b)),
                                  ),
                                ],
                              ),
                            ),
                            _Pill(label: "Active", color: ProtoTokens.green, bg: ProtoTokens.greenBg, border: ProtoTokens.greenBorder, b: b),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(height: 0.5, color: ProtoTokens.green.withValues(alpha: 0.15)),
                        const SizedBox(height: 14),
                        Row(
                          children: <Widget>[
                            Expanded(child: _HeroStat(label: "Est. Wait", value: "18 min", valueGreen: true, b: b)),
                            Container(width: 0.5, height: 36, color: ProtoTokens.green.withValues(alpha: 0.15)),
                            Expanded(child: _HeroStat(label: "Bay", value: "Bay 3", valueGreen: false, b: b)),
                            Container(width: 0.5, height: 36, color: ProtoTokens.green.withValues(alpha: 0.15)),
                            Expanded(child: _HeroStat(label: "Service", value: "Inspection", valueGreen: false, b: b)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _sectionRow(context, "Quick Access", null)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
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
                            children: <Widget>[
                              _QuickTile(
                                icon: Icons.confirmation_number_outlined,
                                iconColor: ProtoTokens.green,
                                iconBg: ProtoTokens.greenBg,
                                title: "Get Queue",
                                subtitle: "Take a number",
                                surface: surface,
                                b: b,
                                onTap: () => Navigator.pushNamed(context, "/queue/detecting"),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _QuickTile(
                                icon: Icons.show_chart_rounded,
                                iconColor: ProtoTokens.amber,
                                iconBg: ProtoTokens.amberBg,
                                title: "Live Status",
                                subtitle: "Track your car",
                                surface: surface,
                                b: b,
                                onTap: () => Navigator.pushNamed(context, "/queue/status"),
                              ),
                            ],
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
                            children: <Widget>[
                              _QuickTile(
                                icon: Icons.calendar_month_outlined,
                                iconColor: ProtoTokens.blue,
                                iconBg: ProtoTokens.blueBg,
                                title: "E-Appointment",
                                subtitle: "Reserve a slot",
                                surface: surface,
                                b: b,
                                onTap: () => Navigator.pushNamed(context, "/appointment"),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              _QuickTile(
                                icon: Icons.star_outline_rounded,
                                iconColor: ProtoTokens.purple,
                                iconBg: ProtoTokens.purpleBg,
                                title: "My Rewards",
                                subtitle: "View points",
                                surface: surface,
                                b: b,
                                onTap: () => Navigator.pushNamed(context, "/rewards"),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text("Recent Services", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                    TextButton(
                      onPressed: () => Navigator.pushNamed(context, "/my-cars"),
                      child: Text("All", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.green)),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(22, 0, 22, 100),
              sliver: SliverList(
                delegate: SliverChildListDelegate(<Widget>[
                  _ActivityRow(
                    icon: Icons.build_outlined,
                    iconBg: ProtoTokens.greenBg,
                    iconColor: ProtoTokens.green,
                    title: "Engine Inspection",
                    subtitle: "Myvi 1.5 · #SR-00421",
                    badge: "Done",
                    badgeGreen: true,
                    time: "Yesterday",
                    border: border,
                    b: b,
                  ),
                  _ActivityRow(
                    icon: Icons.opacity_outlined,
                    iconBg: ProtoTokens.amberBg,
                    iconColor: ProtoTokens.amber,
                    title: "Oil & Filter Change",
                    subtitle: "Ativa 1.0 · #SR-00398",
                    badge: "In Progress",
                    badgeAmber: true,
                    time: "Today 10:30",
                    border: border,
                    b: b,
                  ),
                  _ActivityRow(
                    icon: Icons.sync_outlined,
                    iconBg: ProtoTokens.blueBg,
                    iconColor: ProtoTokens.blue,
                    title: "Tyre Rotation",
                    subtitle: "Axia 1.0 · #SR-00380",
                    badge: "Done",
                    badgeGreen: true,
                    time: "3 days ago",
                    border: border,
                    b: b,
                    showBorder: false,
                  ),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionRow(BuildContext context, String title, String? action) {
    final Brightness b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
          if (action != null) Text(action, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.green)),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, required this.bg, required this.border, required this.b});

  final String label;
  final Color color;
  final Color bg;
  final Color border;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.circle, size: 6, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value, required this.valueGreen, required this.b});

  final String label;
  final String value;
  final bool valueGreen;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 9.5,
              color: ProtoTokens.textMuted(b),
              fontWeight: FontWeight.w600,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: valueGreen ? ProtoTokens.green : ProtoTokens.textPrimary(b),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.surface,
    required this.b,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final Color surface;
  final Brightness b;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(ProtoTokens.r16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ProtoTokens.r16),
            border: Border.all(color: ProtoTokens.divider(b)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(height: 8),
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.time,
    required this.border,
    required this.b,
    this.badgeGreen = false,
    this.badgeAmber = false,
    this.showBorder = true,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String badge;
  final String time;
  final Color border;
  final Brightness b;
  final bool badgeGreen;
  final bool badgeAmber;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    Color badgeBg = ProtoTokens.bg3;
    Color badgeFg = ProtoTokens.textSecondary(b);
    if (badgeGreen) {
      badgeBg = ProtoTokens.greenBg;
      badgeFg = ProtoTokens.green;
    } else if (badgeAmber) {
      badgeBg = ProtoTokens.amberBg;
      badgeFg = ProtoTokens.amber;
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: showBorder ? Border(bottom: BorderSide(color: ProtoTokens.divider(b))) : null,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeFg.withValues(alpha: 0.25)),
                ),
                child: Text(badge, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeFg)),
              ),
              const SizedBox(height: 3),
              Text(time, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
            ],
          ),
        ],
      ),
    );
  }
}
