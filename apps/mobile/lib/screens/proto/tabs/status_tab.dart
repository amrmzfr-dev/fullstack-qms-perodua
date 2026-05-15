import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";

class ProtoStatusTab extends StatelessWidget {
  const ProtoStatusTab({super.key});

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(22, 6, 22, 100),
          children: <Widget>[
            Text(
              "Service Status",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: -0.8, color: ProtoTokens.textPrimary(b)),
            ),
            const SizedBox(height: 4),
            Text(
              "#SR-00421 · Myvi 1.5 VVT-i",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b)),
            ),
            const SizedBox(height: 16),
            DecoratedBox(
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(ProtoTokens.r20),
                border: Border.all(color: ProtoTokens.fieldOutline(b)),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                "In Progress — 60%",
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b)),
                              ),
                              const SizedBox(height: 2),
                              Text("Est. completion 11:45 AM", style: TextStyle(fontSize: 11, color: ProtoTokens.textMuted(b))),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: ProtoTokens.amberBg,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: ProtoTokens.amberBorder.withValues(alpha: 0.4)),
                          ),
                          child: const Text("Active", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: ProtoTokens.amber)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: 0.6,
                        minHeight: 4,
                        backgroundColor: ProtoTokens.bg4,
                        color: ProtoTokens.green,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      "3 of 5 steps complete",
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ProtoTokens.green),
                    ),
                    const SizedBox(height: 18),
                    _Step(done: true, title: "Vehicle Check-In", subtitle: "09:05 AM · Reception", b: b, showLineBelow: true, lineDone: true),
                    _Step(done: true, title: "Initial Inspection", subtitle: "09:22 AM · Foreman", b: b, showLineBelow: true, lineDone: true),
                    _Step(done: true, title: "Parts Confirmed", subtitle: "09:50 AM · Stores", b: b, showLineBelow: true, lineDone: true),
                    _Step(current: true, index: 4, title: "Servicing", subtitle: "In progress · Tech: Ali Hassan", b: b, showLineBelow: true, lineDone: false),
                    _Step(pending: true, index: 5, title: "QC & Handover", subtitle: "Pending", b: b, showLineBelow: false, lineDone: false),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _InfoCell(label: "Technician", value: "Ali Hassan", b: b, surface: surface)),
                    const SizedBox(width: 8),
                    Expanded(child: _InfoCell(label: "Bay", value: "Bay 3", b: b, surface: surface, valueGreen: true)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(child: _InfoCell(label: "Est. Cost", value: "RM 240", b: b, surface: surface)),
                    const SizedBox(width: 8),
                    Expanded(child: _InfoCell(label: "Ready by", value: "11:45 AM", b: b, surface: surface, valueGreen: true)),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({
    required this.title,
    required this.subtitle,
    required this.b,
    required this.showLineBelow,
    required this.lineDone,
    this.done = false,
    this.current = false,
    this.pending = false,
    this.index = 0,
  });

  final String title;
  final String subtitle;
  final Brightness b;
  final bool showLineBelow;
  final bool lineDone;
  final bool done;
  final bool current;
  final bool pending;
  final int index;

  @override
  Widget build(BuildContext context) {
    Widget dot;
    if (done) {
      dot = Container(
        width: 22,
        height: 22,
        decoration: const BoxDecoration(shape: BoxShape.circle, color: ProtoTokens.green),
        child: const Icon(Icons.check, size: 10, color: ProtoTokens.onGreenButton),
      );
    } else if (current) {
      dot = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ProtoTokens.surface(b),
          border: Border.all(color: ProtoTokens.green, width: 1.5),
        ),
        child: Text("$index", style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: ProtoTokens.green)),
      );
    } else {
      dot = Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: ProtoTokens.bg4,
        ),
        child: Text(
          "$index",
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: ProtoTokens.textMuted(b)),
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Column(
          children: <Widget>[
            dot,
            if (showLineBelow)
              Container(
                width: 1.5,
                height: 28,
                margin: const EdgeInsets.symmetric(vertical: 2),
                color: lineDone ? ProtoTokens.green : ProtoTokens.divider(b),
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(bottom: pending ? 0 : 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: current
                        ? ProtoTokens.green
                        : pending
                            ? ProtoTokens.textMuted(b)
                            : ProtoTokens.textPrimary(b),
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoCell extends StatelessWidget {
  const _InfoCell({
    required this.label,
    required this.value,
    required this.b,
    required this.surface,
    this.valueGreen = false,
  });

  final String label;
  final String value;
  final Brightness b;
  final Color surface;
  final bool valueGreen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ProtoTokens.borderFor(b)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.5, color: ProtoTokens.textMuted(b)),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: valueGreen ? ProtoTokens.green : ProtoTokens.textPrimary(b),
            ),
          ),
        ],
      ),
    );
  }
}
