import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/proto/appointment_screen.dart";
import "package:perodua_qms_mobile/screens/proto/family_account_screen.dart";
import "package:perodua_qms_mobile/screens/proto/my_cars_screen.dart";
import "package:perodua_qms_mobile/screens/proto/rewards_screen.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";

class ProtoProfileTab extends StatelessWidget {
  const ProtoProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text("Profile", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: ProtoTokens.textPrimary(b))),
                  const SizedBox(height: 4),
                  Text("Manage your account", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 22, 24),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: ProtoTokens.greenBg,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.6), width: 1.5),
                    ),
                    child: Text("AF", style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ProtoTokens.green)),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text("Ahmad Faris", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.5, color: ProtoTokens.textPrimary(b))),
                        const SizedBox(height: 2),
                        Text(
                          "+60 12 345 6789 · ahmad@email.com",
                          style: TextStyle(fontSize: 11, color: ProtoTokens.textMuted(b)),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: <Widget>[
                            Icon(Icons.verified_rounded, size: 13, color: ProtoTokens.green),
                            const SizedBox(width: 4),
                            Text("Identity Verified", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.green)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: ProtoTokens.divider(b)),
            _MenuRow(
              icon: Icons.directions_car_outlined,
              iconBg: ProtoTokens.blueBg,
              iconColor: ProtoTokens.blue,
              title: "My Cars",
              subtitle: "Manage registered vehicles",
              value: "3",
              border: border,
              b: b,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const MyCarsScreen())),
            ),
            _MenuRow(
              icon: Icons.people_outline_rounded,
              iconBg: ProtoTokens.greenBg,
              iconColor: ProtoTokens.green,
              title: "Family Account",
              subtitle: "Manage family members",
              value: "4",
              border: border,
              b: b,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const FamilyAccountScreen())),
            ),
            _MenuRow(
              icon: Icons.star_outline_rounded,
              iconBg: ProtoTokens.purpleBg,
              iconColor: ProtoTokens.purple,
              title: "My Rewards",
              subtitle: "2,450 pts · Gold tier",
              border: border,
              b: b,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const RewardsScreen())),
            ),
            _MenuRow(
              icon: Icons.calendar_month_outlined,
              iconBg: ProtoTokens.amberBg,
              iconColor: ProtoTokens.amber,
              title: "E-Appointments",
              subtitle: "Upcoming bookings",
              border: border,
              b: b,
              onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const AppointmentScreen())),
            ),
            _MenuRow(
              icon: Icons.notifications_none_rounded,
              iconBg: ProtoTokens.redBg,
              iconColor: ProtoTokens.red,
              title: "Notifications",
              subtitle: "3 unread alerts",
              border: border,
              b: b,
              onTap: () => Navigator.pushNamed(context, "/notifications"),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
              child: Divider(height: 1, color: ProtoTokens.divider(b)),
            ),
            _MenuRow(
              icon: Icons.settings_outlined,
              iconBg: ProtoTokens.bg3,
              iconColor: ProtoTokens.textSecondary(b),
              title: "Settings",
              subtitle: "Privacy, security, language",
              border: border,
              b: b,
              onTap: () {},
            ),
            _MenuRow(
              icon: Icons.help_outline_rounded,
              iconBg: ProtoTokens.bg3,
              iconColor: ProtoTokens.textSecondary(b),
              title: "Help & Support",
              subtitle: "FAQs, contact us",
              border: border,
              b: b,
              onTap: () {},
            ),
            _MenuRow(
              icon: Icons.logout_rounded,
              iconBg: ProtoTokens.redBg,
              iconColor: ProtoTokens.red,
              title: "Log Out",
              subtitle: "",
              border: border,
              b: b,
              danger: true,
              showChevron: false,
              onTap: () {
                Navigator.pushNamedAndRemoveUntil(context, "/login", (Route<dynamic> r) => false);
              },
              showBorder: false,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.border,
    required this.b,
    required this.onTap,
    this.value,
    this.danger = false,
    this.showChevron = true,
    this.showBorder = true,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final Color border;
  final Brightness b;
  final VoidCallback onTap;
  final String? value;
  final bool danger;
  final bool showChevron;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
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
            children: <Widget>[
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(11)),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: danger ? ProtoTokens.red : ProtoTokens.textPrimary(b)),
                    ),
                    if (subtitle.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(subtitle, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                    ],
                  ],
                ),
              ),
              if (value != null)
                Text(value!, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.textSecondary(b))),
              if (showChevron) ...<Widget>[
                if (value != null) const SizedBox(width: 6),
                Icon(Icons.chevron_right_rounded, color: ProtoTokens.textMuted(b), size: 20),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
