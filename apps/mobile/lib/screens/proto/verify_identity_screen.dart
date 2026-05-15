import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class VerifyIdentityScreen extends StatelessWidget {
  const VerifyIdentityScreen({super.key});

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
              title: "Verify Identity",
              subtitle: "One-time verification to secure your account",
              onBack: () => Navigator.pop(context),
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(ProtoTokens.r20),
                        border: Border.all(color: ProtoTokens.blueBorder.withValues(alpha: 0.5)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: <Widget>[
                            Container(
                              width: 64,
                              height: 64,
                              decoration: BoxDecoration(
                                color: ProtoTokens.blueBg,
                                borderRadius: BorderRadius.circular(ProtoTokens.r20),
                              ),
                              child: Icon(Icons.badge_outlined, size: 30, color: ProtoTokens.blue),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              "MyKad Verification",
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ProtoTokens.textPrimary(b), letterSpacing: -0.4),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Upload a photo of your National ID card to verify your identity. Your data is encrypted and secure.",
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 11, height: 1.6, color: ProtoTokens.textMuted(b)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _VerifyStepRow(
                    numLabel: Icon(Icons.check, size: 11, color: ProtoTokens.green),
                    title: "Account Created",
                    subtitle: "Phone & email confirmed",
                    done: true,
                    border: border,
                    b: b,
                  ),
                  _VerifyStepRow(
                    numLabel: Text("2", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ProtoTokens.blue)),
                    title: "Upload MyKad",
                    subtitle: "Front and back required",
                    highlight: true,
                    border: border,
                    b: b,
                  ),
                  _VerifyStepRow(
                    numLabel: Text("3", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ProtoTokens.textMuted(b))),
                    title: "Face Match",
                    subtitle: "Quick selfie check",
                    mutedTitle: true,
                    border: border,
                    b: b,
                    isLast: true,
                  ),
                  const ProtoSectionLabel("MyKad — Front"),
                  _UploadBox(icon: Icons.photo_camera_outlined, b: b, surface: surface, border: border),
                  const ProtoSectionLabel("MyKad — Back"),
                  _UploadBox(icon: Icons.image_outlined, b: b, surface: surface, border: border),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 10),
                    child: ProtoPrimaryButton(
                      label: "Continue Verification",
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(context, "/main", (Route<dynamic> r) => false);
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 30),
                    child: ProtoSecondaryButton(
                      label: "Skip for Now",
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(context, "/main", (Route<dynamic> r) => false);
                      },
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

class _VerifyStepRow extends StatelessWidget {
  const _VerifyStepRow({
    required this.numLabel,
    required this.title,
    required this.subtitle,
    required this.border,
    required this.b,
    this.done = false,
    this.highlight = false,
    this.mutedTitle = false,
    this.isLast = false,
  });

  final Widget numLabel;
  final String title;
  final String subtitle;
  final Color border;
  final Brightness b;
  final bool done;
  final bool highlight;
  final bool mutedTitle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: ProtoTokens.divider(b))),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? ProtoTokens.greenBg : highlight ? ProtoTokens.blueBg : ProtoTokens.bg3,
              border: Border.all(
                color: done ? ProtoTokens.greenBorder : highlight ? ProtoTokens.blueBorder : ProtoTokens.fieldOutline(b),
              ),
            ),
            alignment: Alignment.center,
            child: numLabel,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: highlight
                        ? ProtoTokens.blue
                        : mutedTitle
                            ? ProtoTokens.textMuted(b)
                            : ProtoTokens.textPrimary(b),
                  ),
                ),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UploadBox extends StatelessWidget {
  const _UploadBox({required this.icon, required this.b, required this.surface, required this.border});

  final IconData icon;
  final Brightness b;
  final Color surface;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 12),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(ProtoTokens.r16),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(ProtoTokens.r16),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(ProtoTokens.r16),
              border: Border.all(color: ProtoTokens.fieldOutline(b), width: 1.5),
            ),
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              children: <Widget>[
                Icon(icon, size: 28, color: ProtoTokens.textMuted(b)),
                const SizedBox(height: 8),
                Text("Take photo or upload", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: ProtoTokens.textSecondary(b))),
                const SizedBox(height: 4),
                Text("JPG, PNG — Max 5MB", style: TextStyle(fontSize: 10, color: ProtoTokens.textMuted(b))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
