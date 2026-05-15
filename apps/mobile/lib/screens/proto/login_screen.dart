import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/proto/verify_identity_screen.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _signup = false;
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color bg = ProtoTokens.scaffoldBg(b);
    final Color surface = ProtoTokens.surface(b);
    final Color border = ProtoTokens.borderFor(b);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 40, 22, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: ProtoTokens.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.directions_car_rounded, color: ProtoTokens.onGreenButton, size: 20),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        "Perodua",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: ProtoTokens.textPrimary(b),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 36),
                  Text(
                    "Your car,\nalways taken care of.",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      height: 1.25,
                      color: ProtoTokens.textPrimary(b),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Queue, book and track your service",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: ProtoTokens.textMuted(b)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(ProtoTokens.r12),
                  border: Border.all(color: border),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _TabChip(label: "Log In", selected: !_signup, onTap: () => setState(() => _signup = false)),
                    ),
                    Expanded(
                      child: _TabChip(label: "Sign Up", selected: _signup, onTap: () => setState(() => _signup = true)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (!_signup) ..._loginFields(b, surface, border) else ..._signupFields(b, surface, border),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
              child: Row(
                children: <Widget>[
                  Expanded(child: Divider(color: ProtoTokens.divider(b))),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      "or continue with",
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: ProtoTokens.textMuted(b)),
                    ),
                  ),
                  Expanded(child: Divider(color: ProtoTokens.divider(b))),
                ],
              ),
            ),
            _SocialRow(
              icon: Icons.g_mobiledata_rounded,
              iconColor: const Color(0xFFEA4335),
              label: "Google",
              onTap: () {},
            ),
            const SizedBox(height: 10),
            _SocialRow(
              icon: Icons.apple,
              iconColor: ProtoTokens.textPrimary(b),
              label: "Apple",
              onTap: () {},
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
              child: Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 11, color: ProtoTokens.textMuted(b)),
                  children: <InlineSpan>[
                    const TextSpan(text: "By continuing, you agree to Perodua's "),
                    TextSpan(
                      text: "Terms",
                      style: TextStyle(color: ProtoTokens.green, fontWeight: FontWeight.w600),
                    ),
                    const TextSpan(text: " and "),
                    TextSpan(
                      text: "Privacy Policy",
                      style: TextStyle(color: ProtoTokens.green, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _loginFields(Brightness b, Color surface, Color border) {
    return <Widget>[
      _LabeledField(
        label: "Phone / Email",
        hint: "+60 12 345 6789",
        suffix: Icons.phone_rounded,
        surface: surface,
        border: border,
        b: b,
      ),
      _LabeledField(
        label: "Password",
        hint: "••••••••",
        obscure: _obscure,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        surface: surface,
        border: border,
        b: b,
      ),
      Align(
        alignment: Alignment.centerRight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 8),
          child: TextButton(
            onPressed: () {},
            child: Text("Forgot password?", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: ProtoTokens.green)),
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: ProtoPrimaryButton(
          label: "Log In",
          onPressed: () {
            Navigator.pushReplacementNamed(context, "/main");
          },
        ),
      ),
    ];
  }

  List<Widget> _signupFields(Brightness b, Color surface, Color border) {
    return <Widget>[
      _LabeledField(label: "Full Name", hint: "Ahmad Faris", suffix: Icons.person_outline_rounded, surface: surface, border: border, b: b),
      _LabeledField(label: "Phone Number", hint: "+60 12 345 6789", suffix: Icons.phone_rounded, surface: surface, border: border, b: b),
      _LabeledField(label: "Email", hint: "ahmad@email.com", suffix: Icons.mail_outline_rounded, surface: surface, border: border, b: b),
      _LabeledField(
        label: "Password",
        hint: "••••••••",
        obscure: _obscure,
        onToggleObscure: () => setState(() => _obscure = !_obscure),
        surface: surface,
        border: border,
        b: b,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        child: ProtoPrimaryButton(
          label: "Create Account",
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (BuildContext context) => const VerifyIdentityScreen()),
            );
          },
        ),
      ),
    ];
  }
}

class _TabChip extends StatelessWidget {
  const _TabChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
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
                  fontSize: 12,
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

class _LabeledField extends StatelessWidget {
  const _LabeledField({
    required this.label,
    required this.hint,
    required this.surface,
    required this.border,
    required this.b,
    this.suffix,
    this.obscure = false,
    this.onToggleObscure,
  });

  final String label;
  final String hint;
  final Color surface;
  final Color border;
  final Brightness b;
  final IconData? suffix;
  final bool obscure;
  final VoidCallback? onToggleObscure;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
              color: ProtoTokens.textSecondary(b),
            ),
          ),
          const SizedBox(height: 6),
          TextField(
            obscureText: obscure,
            style: TextStyle(fontSize: 13, color: ProtoTokens.textPrimary(b)),
            decoration: InputDecoration(
              hintText: hint,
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
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(ProtoTokens.r12),
                borderSide: const BorderSide(color: ProtoTokens.greenBorder, width: 1),
              ),
              suffixIcon: onToggleObscure != null
                  ? IconButton(
                      onPressed: onToggleObscure,
                      icon: Icon(obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18, color: ProtoTokens.textMuted(b)),
                    )
                  : suffix != null
                      ? Icon(suffix, size: 16, color: ProtoTokens.textMuted(b))
                      : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialRow extends StatelessWidget {
  const _SocialRow({required this.icon, required this.iconColor, required this.label, required this.onTap});

  final IconData icon;
  final Color iconColor;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 13),
          side: BorderSide(color: ProtoTokens.fieldOutline(b)),
          backgroundColor: ProtoTokens.surface(b),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(ProtoTokens.r12)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: ProtoTokens.textPrimary(b))),
          ],
        ),
      ),
    );
  }
}
