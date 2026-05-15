import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  int _tab = 0;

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
              title: "My Rewards",
              subtitle: "Perodua Privilege Programme",
              onBack: () => Navigator.pop(context),
              backLabel: "Profile",
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: <Color>[Color(0xFF0F2D1E), Color(0xFF142B1A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(ProtoTokens.r20),
                        border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.45)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: ProtoTokens.green.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.4)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const <Widget>[
                                  Icon(Icons.workspace_premium_outlined, size: 14, color: ProtoTokens.amber),
                                  SizedBox(width: 6),
                                  Text("Gold Member", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ProtoTokens.amber)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "2,450",
                              style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: -3, height: 1, color: ProtoTokens.green),
                            ),
                            Text(
                              "PRIVILEGE POINTS",
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: ProtoTokens.textMuted(b)),
                            ),
                            const SizedBox(height: 12),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: 0.62,
                                minHeight: 6,
                                backgroundColor: Colors.black.withValues(alpha: 0.4),
                                color: ProtoTokens.green,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: <Widget>[
                                Text("Gold · 2,450 pts", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: ProtoTokens.textMuted(b))),
                                Text("Platinum · 4,000 pts", style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: ProtoTokens.textMuted(b))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(ProtoTokens.r12),
                        border: Border.all(color: ProtoTokens.borderFor(b)),
                      ),
                      child: Row(
                        children: <Widget>[
                          Expanded(child: _RTab(label: "Vouchers", selected: _tab == 0, onTap: () => setState(() => _tab = 0), b: b)),
                          Expanded(child: _RTab(label: "History", selected: _tab == 1, onTap: () => setState(() => _tab = 1), b: b)),
                          Expanded(child: _RTab(label: "Redeem", selected: _tab == 2, onTap: () => setState(() => _tab = 2), b: b)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (_tab == 0) ..._vouchers(b, surface, border),
                  if (_tab == 1) ..._history(b, border),
                  if (_tab == 2) ..._redeem(b, surface, border),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _vouchers(Brightness b, Color surface, Color border) {
    return <Widget>[
      _Voucher(title: "Service Discount", sub: "Any full service visit", amount: "RM 30", green: true, expiry: "Exp 31 Dec 2026", b: b, surface: surface, border: border),
      _Voucher(title: "Free Oil Change", sub: "Engine oil & filter included", amount: "FREE", amber: true, expiry: "Exp 30 Jun 2026", b: b, surface: surface, border: border),
      _Voucher(title: "Tyre Rotation", sub: "Redeemable at any SC", amount: "RM 15", green: true, expiry: "Exp 31 Mar 2026", b: b, surface: surface, border: border),
    ];
  }

  List<Widget> _history(Brightness b, Color border) {
    return <Widget>[
      _PtsRow(icon: Icons.build_outlined, iconBg: ProtoTokens.greenBg, iconColor: ProtoTokens.green, title: "Full Service — WHV 6688", sub: "SC Cyberjaya · 14 May 2026", value: "+250 pts", earn: true, border: border, b: b),
      _PtsRow(icon: Icons.card_giftcard_outlined, iconBg: ProtoTokens.redBg, iconColor: ProtoTokens.red, title: "Voucher Redeemed", sub: "RM30 service discount used", value: "-500 pts", earn: false, border: border, b: b),
      _PtsRow(icon: Icons.opacity_outlined, iconBg: ProtoTokens.greenBg, iconColor: ProtoTokens.green, title: "Oil Change — VEY 5566", sub: "SC PJ Utama · 2 Mar 2026", value: "+100 pts", earn: true, border: border, b: b),
      _PtsRow(icon: Icons.sync_outlined, iconBg: ProtoTokens.greenBg, iconColor: ProtoTokens.green, title: "Tyre Rotation — VGH 2211", sub: "SC Shah Alam · 10 Jan 2026", value: "+80 pts", earn: true, border: border, b: b, showBorder: false),
    ];
  }

  List<Widget> _redeem(Brightness b, Color surface, Color border) {
    return <Widget>[
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: _RedeemRow(title: "RM 10 Voucher", sub: "200 pts required", surface: surface, border: border, b: b, enabled: true),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(22, 10, 22, 10),
        child: _RedeemRow(title: "RM 30 Voucher", sub: "500 pts required", surface: surface, border: border, b: b, enabled: true),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: _RedeemRow(title: "Free Oil Change", sub: "800 pts required", surface: surface, border: border, b: b, enabled: false),
      ),
    ];
  }
}

class _RTab extends StatelessWidget {
  const _RTab({required this.label, required this.selected, required this.onTap, required this.b});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: Material(
        color: selected ? (b == Brightness.dark ? ProtoTokens.bg4 : const Color(0xFFE8E8ED)) : Colors.transparent,
        borderRadius: BorderRadius.circular(ProtoTokens.r8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(ProtoTokens.r8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected ? ProtoTokens.textPrimary(b) : ProtoTokens.textSecondary(b),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Voucher extends StatelessWidget {
  const _Voucher({
    required this.title,
    required this.sub,
    required this.amount,
    required this.expiry,
    required this.b,
    required this.surface,
    required this.border,
    this.green = false,
    this.amber = false,
  });

  final String title;
  final String sub;
  final String amount;
  final String expiry;
  final Brightness b;
  final Color surface;
  final Color border;
  final bool green;
  final bool amber;

  @override
  Widget build(BuildContext context) {
    final Color stripe = green ? ProtoTokens.green : ProtoTokens.amber;
    final Color amt = amber ? ProtoTokens.amber : ProtoTokens.green;
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 10),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(ProtoTokens.r16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ProtoTokens.r16),
              border: Border.all(color: ProtoTokens.borderFor(b)),
            ),
            clipBehavior: Clip.antiAlias,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(width: 5, color: stripe),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: <Widget>[
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                                const SizedBox(height: 2),
                                Text(sub, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Text(amount, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: -0.5, color: amt)),
                              const SizedBox(height: 2),
                              Text(expiry, style: TextStyle(fontSize: 9, color: ProtoTokens.textMuted(b))),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PtsRow extends StatelessWidget {
  const _PtsRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.sub,
    required this.value,
    required this.earn,
    required this.border,
    required this.b,
    this.showBorder = true,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String sub;
  final String value;
  final bool earn;
  final Color border;
  final Brightness b;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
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
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: earn ? ProtoTokens.green : ProtoTokens.red,
            ),
          ),
        ],
      ),
    );
  }
}

class _RedeemRow extends StatelessWidget {
  const _RedeemRow({required this.title, required this.sub, required this.surface, required this.border, required this.b, required this.enabled});

  final String title;
  final String sub;
  final Color surface;
  final Color border;
  final Brightness b;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        border: Border.all(color: ProtoTokens.borderFor(b)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
          TextButton(
            onPressed: enabled ? () {} : null,
            style: TextButton.styleFrom(
              backgroundColor: enabled ? ProtoTokens.greenBg : ProtoTokens.bg3,
              foregroundColor: enabled ? ProtoTokens.green : ProtoTokens.textMuted(b),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: enabled ? ProtoTokens.greenBorder.withValues(alpha: 0.45) : ProtoTokens.fieldOutline(b)),
              ),
            ),
            child: Text(enabled ? "Redeem" : "Insufficient", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
