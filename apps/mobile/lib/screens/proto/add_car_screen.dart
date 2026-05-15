import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";
import "package:perodua_qms_mobile/widgets/proto_widgets.dart";

class AddCarScreen extends StatefulWidget {
  const AddCarScreen({super.key});

  @override
  State<AddCarScreen> createState() => _AddCarScreenState();
}

class _AddCarScreenState extends State<AddCarScreen> {
  int _model = 0;
  final TextEditingController _plate = TextEditingController(text: "WHV 6688");

  static const List<String> _models = <String>["Myvi", "Axia", "Ativa", "Bezza", "Aruz", "Alza"];

  Widget _modelChip(Brightness b, Color surface, int i) {
    final bool on = _model == i;
    return InkWell(
      onTap: () => setState(() => _model = i),
      borderRadius: BorderRadius.circular(ProtoTokens.r12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? ProtoTokens.greenBg : surface,
          borderRadius: BorderRadius.circular(ProtoTokens.r12),
          border: Border.all(color: on ? ProtoTokens.greenBorder.withValues(alpha: 0.55) : ProtoTokens.borderFor(b)),
        ),
        child: Text(
          _models[i],
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: on ? ProtoTokens.green : ProtoTokens.textSecondary(b),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            ProtoPageHeader(
              title: "Add New Car",
              subtitle: "Register a Perodua vehicle",
              onBack: () => Navigator.pop(context),
              backLabel: "My Cars",
            ),
            Expanded(
              child: ListView(
                children: <Widget>[
                  const ProtoSectionLabel("Vehicle Model"),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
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
                                children: <Widget>[_modelChip(b, surface, 0)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_modelChip(b, surface, 1)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_modelChip(b, surface, 2)],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_modelChip(b, surface, 3)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_modelChip(b, surface, 4)],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[_modelChip(b, surface, 5)],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _Field(label: "Year", hint: "2021", icon: Icons.calendar_today_outlined, surface: surface, border: border, b: b),
                  _Field(label: "Variant", hint: "1.5L AV", icon: Icons.tune_outlined, surface: surface, border: border, b: b),
                  const ProtoSectionLabel("Plate Number"),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 22),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: ProtoTokens.bg3,
                        borderRadius: BorderRadius.circular(ProtoTokens.r12),
                        border: Border.all(color: ProtoTokens.fieldOutline(b)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        child: Row(
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Column(
                                children: <Widget>[
                                  Text(
                                    "MALAYSIA",
                                    style: TextStyle(fontSize: 7, fontWeight: FontWeight.w700, letterSpacing: 0.5, color: const Color(0xFF003B87)),
                                  ),
                                  const SizedBox(height: 1),
                                  ListenableBuilder(
                                    listenable: _plate,
                                    builder: (_, __) {
                                      final String t = _plate.text.trim().isEmpty ? "WHV 6688" : _plate.text.trim().toUpperCase();
                                      return Text(
                                        t,
                                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 2, color: Colors.black),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text("Live preview", style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: ProtoTokens.textSecondary(b))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          "NUMBER PLATE",
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: ProtoTokens.textSecondary(b)),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _plate,
                          textCapitalization: TextCapitalization.characters,
                          style: TextStyle(fontSize: 13, color: ProtoTokens.textPrimary(b)),
                          decoration: InputDecoration(
                            hintText: "e.g. WHV 6688",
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
                      ],
                    ),
                  ),
                  _Field(label: "Vehicle Identification No. (VIN)", hint: "17-digit VIN", icon: Icons.qr_code_scanner_outlined, surface: surface, border: border, b: b),
                  _Field(label: "Colour", hint: "e.g. Silver", icon: Icons.palette_outlined, surface: surface, border: border, b: b),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
                    child: ProtoPrimaryButton(
                      label: "Add Vehicle",
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 0, 22, 32),
                    child: ProtoSecondaryButton(label: "Cancel", onPressed: () => Navigator.pop(context)),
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

class _Field extends StatelessWidget {
  const _Field({required this.label, required this.hint, required this.icon, required this.surface, required this.border, required this.b});

  final String label;
  final String hint;
  final IconData icon;
  final Color surface;
  final Color border;
  final Brightness b;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 0, 22, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.4, color: ProtoTokens.textSecondary(b)),
          ),
          const SizedBox(height: 6),
          TextField(
            style: TextStyle(fontSize: 13, color: ProtoTokens.textPrimary(b)),
            decoration: InputDecoration(
              hintText: hint,
              filled: true,
              fillColor: surface,
              suffixIcon: Icon(icon, size: 16, color: ProtoTokens.textMuted(b)),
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
        ],
      ),
    );
  }
}
