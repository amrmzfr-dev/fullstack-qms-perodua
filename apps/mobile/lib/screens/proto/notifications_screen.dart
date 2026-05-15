import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: ProtoTokens.textSecondary(b)),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "Notifications",
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: ProtoTokens.textPrimary(b)),
                        ),
                        Text("3 unread", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {},
                    child: Text("Mark all read", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.green)),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  const ProtoSectionLabel("Today"),
                  _Notif(
                    icon: Icons.notifications_none_rounded,
                    iconBg: ProtoTokens.greenBg,
                    iconColor: ProtoTokens.green,
                    title: "Your turn is coming up!",
                    body: "Q47 — 2 customers ahead. Please head to the waiting area near Bay 3.",
                    time: "Just now",
                    unread: true,
                    border: border,
                    b: b,
                  ),
                  _Notif(
                    icon: Icons.schedule_rounded,
                    iconBg: ProtoTokens.amberBg,
                    iconColor: ProtoTokens.amber,
                    title: "Service Update",
                    body: "Parts confirmed for your Myvi WHV 6688. Servicing will begin shortly.",
                    time: "10:15 AM",
                    unread: true,
                    border: border,
                    b: b,
                  ),
                  _Notif(
                    icon: Icons.star_outline_rounded,
                    iconBg: ProtoTokens.purpleBg,
                    iconColor: ProtoTokens.purple,
                    title: "Points Earned!",
                    body: "You earned 250 Privilege Points from your last full service visit.",
                    time: "9:30 AM",
                    unread: true,
                    border: border,
                    b: b,
                  ),
                  const ProtoSectionLabel("Yesterday"),
                  _Notif(
                    icon: Icons.check_circle_outline_rounded,
                    iconBg: ProtoTokens.greenBg,
                    iconColor: ProtoTokens.green,
                    title: "Car Ready for Collection",
                    body: "Your Myvi WHV 6688 is ready. Please proceed to the reception counter.",
                    time: "Yesterday 11:48 AM",
                    unread: false,
                    border: border,
                    b: b,
                  ),
                  _Notif(
                    icon: Icons.calendar_month_outlined,
                    iconBg: ProtoTokens.blueBg,
                    iconColor: ProtoTokens.blue,
                    title: "Appointment Confirmed",
                    body: "Your booking for 20 May at 9:00 AM has been confirmed at SC Cyberjaya.",
                    time: "Yesterday 3:00 PM",
                    unread: false,
                    border: border,
                    b: b,
                  ),
                  const ProtoSectionLabel("Earlier"),
                  _Notif(
                    icon: Icons.warning_amber_rounded,
                    iconBg: ProtoTokens.amberBg,
                    iconColor: ProtoTokens.amber,
                    title: "Service Due Reminder",
                    body: "Your Axia VGH 2211 is due for service soon. Book an appointment today.",
                    time: "3 days ago",
                    unread: false,
                    border: border,
                    b: b,
                  ),
                  _Notif(
                    icon: Icons.card_giftcard_outlined,
                    iconBg: ProtoTokens.redBg,
                    iconColor: ProtoTokens.red,
                    title: "Voucher Expiring Soon",
                    body: "Your Free Oil Change voucher expires on 30 Jun 2026. Use it before it's gone!",
                    time: "1 week ago",
                    unread: false,
                    border: border,
                    b: b,
                    showBorder: false,
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Notif extends StatelessWidget {
  const _Notif({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.body,
    required this.time,
    required this.unread,
    required this.border,
    required this.b,
    this.showBorder = true,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String body;
  final String time;
  final bool unread;
  final Color border;
  final Brightness b;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: unread ? ProtoTokens.green.withValues(alpha: 0.03) : null,
      child: InkWell(
        onTap: () {},
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          decoration: BoxDecoration(
            border: showBorder ? Border(bottom: BorderSide(color: ProtoTokens.divider(b))) : null,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(14)),
                child: Icon(icon, size: 18, color: iconColor),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                    const SizedBox(height: 3),
                    Text(body, style: TextStyle(fontSize: 11, height: 1.5, color: ProtoTokens.textMuted(b))),
                    const SizedBox(height: 4),
                    Text(time, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b))),
                  ],
                ),
              ),
              if (unread)
                Padding(
                  padding: const EdgeInsets.only(left: 8, top: 2),
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: ProtoTokens.green),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
