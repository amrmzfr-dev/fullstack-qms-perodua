import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class FamilyAccountScreen extends StatelessWidget {
  const FamilyAccountScreen({super.key});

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
              title: "Family Account",
              subtitle: "4 members linked",
              onBack: () => Navigator.pop(context),
              backLabel: "Profile",
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 18),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(ProtoTokens.r16),
                        border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.45)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: <Widget>[
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: ProtoTokens.greenBg,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.5)),
                              ),
                              child: Text("AF", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: ProtoTokens.green)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      Flexible(
                                        child: Text(
                                          "Ahmad Faris",
                                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b)),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: ProtoTokens.greenBg,
                                          borderRadius: BorderRadius.circular(20),
                                          border: Border.all(color: ProtoTokens.greenBorder.withValues(alpha: 0.4)),
                                        ),
                                        child: Text("Owner", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: ProtoTokens.green)),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text("3 cars · Gold rewards member", style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const ProtoSectionLabel("Family Members"),
                  _FamMember(initials: "SN", name: "Siti Nora", role: "Spouse", roleColor: ProtoTokens.amber, phone: "+60 11 234 5678", plates: const <String>["WHV 1234"], border: border, b: b),
                  _FamMember(initials: "AF", name: "Adam Faris Jr.", role: "Child", roleColor: ProtoTokens.blue, phone: "+60 16 345 6789", plates: const <String>["VEY 5566", "VGH 2211"], border: border, b: b),
                  _FamMember(
                    initials: "RA",
                    name: "Raihan Aziz",
                    role: "Parent",
                    roleColor: ProtoTokens.purple,
                    phone: "+60 12 987 6543",
                    plates: const <String>["VBB 9900"],
                    border: border,
                    b: b,
                    showBorder: false,
                  ),
                  InkWell(
                    onTap: () {},
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(22, 14, 22, 40),
                      child: Row(
                        children: <Widget>[
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: ProtoTokens.bg3,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: ProtoTokens.fieldOutline(b), width: 1.5),
                            ),
                            child: Icon(Icons.person_add_outlined, size: 18, color: ProtoTokens.textMuted(b)),
                          ),
                          const SizedBox(width: 12),
                          Text("Add Family Member", style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ProtoTokens.textSecondary(b))),
                        ],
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

class _FamMember extends StatelessWidget {
  const _FamMember({
    required this.initials,
    required this.name,
    required this.role,
    required this.roleColor,
    required this.phone,
    required this.plates,
    required this.border,
    required this.b,
    this.showBorder = true,
  });

  final String initials;
  final String name;
  final String role;
  final Color roleColor;
  final String phone;
  final List<String> plates;
  final Color border;
  final Brightness b;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    return Container(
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
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: roleColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: roleColor.withValues(alpha: 0.25)),
            ),
            child: Text(initials, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: roleColor)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: ProtoTokens.textPrimary(b))),
                    const SizedBox(width: 6),
                    Text(role.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.3, color: roleColor)),
                  ],
                ),
                const SizedBox(height: 2),
                Text(phone, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: plates
                      .map(
                        (String p) => Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(color: ProtoTokens.bg3, borderRadius: BorderRadius.circular(6)),
                          child: Text(p, style: TextStyle(fontSize: 9, fontWeight: FontWeight.w600, color: ProtoTokens.textSecondary(b))),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right_rounded, color: ProtoTokens.textMuted(b)),
        ],
      ),
    );
  }
}
