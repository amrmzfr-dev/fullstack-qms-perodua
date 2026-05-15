import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";

class ProtoQueueTab extends StatelessWidget {
  const ProtoQueueTab({super.key});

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
        child: ListView(
          padding: const EdgeInsets.only(bottom: 100),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 6, 22, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    "Live Queue",
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: ProtoTokens.textPrimary(b)),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "SC Cyberjaya · Updated just now",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(ProtoTokens.r20),
                  border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.45)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        "MY TICKET",
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 1, color: ProtoTokens.green),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Q47",
                        style: TextStyle(fontSize: 52, fontWeight: FontWeight.w900, letterSpacing: -4, height: 1.05, color: ProtoTokens.textPrimary(b)),
                      ),
                      const SizedBox(height: 14),
                      Container(height: 0.5, color: ProtoTokens.divider(b)),
                      const SizedBox(height: 14),
                      Row(
                        children: <Widget>[
                          Expanded(child: _MiniStat(label: "Position", value: "4th", b: b)),
                          _v(b),
                          Expanded(child: _MiniStat(label: "Est. Wait", value: "18 min", green: true, b: b)),
                          _v(b),
                          Expanded(child: _MiniStat(label: "Bay", value: "Bay 3", b: b)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              child: Row(
                children: <Widget>[
                  SizedBox(
                    width: 36,
                    child: Text("No.", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ProtoTokens.textMuted(b))),
                  ),
                  Expanded(
                    child: Text("Customer", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ProtoTokens.textMuted(b))),
                  ),
                  Text("Wait", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ProtoTokens.textMuted(b))),
                ],
              ),
            ),
            _QueueRow(no: "Q44", name: "Razif B.", sub: "Full Service · Bay 1", badge: "Serving", badgeGreen: true, border: border, b: b),
            _QueueRow(no: "Q45", name: "Siti Nora", sub: "Tyre Change · Bay 2", wait: "5 min", waitSub: "Next", border: border, b: b),
            _QueueRow(no: "Q46", name: "Kamal H.", sub: "Oil Change", wait: "12 min", waitSub: "Waiting", border: border, b: b),
            _QueueRow(
              no: "Q47",
              name: "You · Ahmad",
              sub: "Inspection · Bay 3",
              wait: "18 min",
              waitSub: "4th",
              border: border,
              b: b,
              highlight: true,
              me: true,
            ),
            _QueueRow(no: "Q48", name: "Hafiz R.", sub: "Brake Check", wait: "26 min", waitSub: "Waiting", border: border, b: b),
            _QueueRow(no: "Q49", name: "Nadia K.", sub: "AC Service", wait: "33 min", waitSub: "Waiting", border: border, b: b, showBorder: false),
          ],
        ),
      ),
    );
  }

  static Widget _v(Brightness b) => Container(width: 0.5, height: 32, color: ProtoTokens.divider(b));
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value, required this.b, this.green = false});

  final String label;
  final String value;
  final Brightness b;
  final bool green;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, letterSpacing: 0.3, color: ProtoTokens.textMuted(b)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: green ? ProtoTokens.green : ProtoTokens.textPrimary(b),
            ),
          ),
        ],
      ),
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({
    required this.no,
    required this.name,
    required this.sub,
    required this.border,
    required this.b,
    this.badge,
    this.badgeGreen = false,
    this.wait,
    this.waitSub,
    this.highlight = false,
    this.me = false,
    this.showBorder = true,
  });

  final String no;
  final String name;
  final String sub;
  final Color border;
  final Brightness b;
  final String? badge;
  final bool badgeGreen;
  final String? wait;
  final String? waitSub;
  final bool highlight;
  final bool me;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    Color boxBg = ProtoTokens.bg3;
    Color boxFg = ProtoTokens.textSecondary(b);
    if (me) {
      boxBg = ProtoTokens.green;
      boxFg = ProtoTokens.onGreenButton;
    } else if (no == "Q44") {
      boxBg = ProtoTokens.greenBg;
      boxFg = ProtoTokens.green;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
      decoration: BoxDecoration(
        color: highlight ? ProtoTokens.green.withValues(alpha: 0.03) : null,
        border: showBorder ? Border(bottom: BorderSide(color: ProtoTokens.divider(b))) : null,
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: boxBg,
              borderRadius: BorderRadius.circular(11),
              border: me ? null : Border.all(color: ProtoTokens.fieldOutline(b)),
            ),
            child: Text(
              no,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: boxFg),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: me ? ProtoTokens.green : ProtoTokens.textPrimary(b),
                  ),
                ),
                const SizedBox(height: 2),
                Text(sub, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
          if (badge != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: badgeGreen ? ProtoTokens.greenBg : ProtoTokens.bg3,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: (badgeGreen ? ProtoTokens.green : ProtoTokens.textMuted(b)).withValues(alpha: 0.3)),
              ),
              child: Text(badge!, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: badgeGreen ? ProtoTokens.green : ProtoTokens.textSecondary(b))),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(wait ?? "", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                const SizedBox(height: 2),
                Text(waitSub ?? "", style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
        ],
      ),
    );
  }
}
