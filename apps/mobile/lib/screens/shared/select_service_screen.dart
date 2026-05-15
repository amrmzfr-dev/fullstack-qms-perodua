import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/app_button.dart";
import "package:perodua_qms_mobile/widgets/service_type_card.dart";
import "package:perodua_qms_mobile/widgets/step_header.dart";

class SelectServiceScreen extends StatefulWidget {
  const SelectServiceScreen({super.key});

  @override
  State<SelectServiceScreen> createState() => _SelectServiceScreenState();
}

class _SelectServiceScreenState extends State<SelectServiceScreen> {
  String? _selected;

  Map<String, dynamic> _args(BuildContext context) {
    final Object? raw = ModalRoute.of(context)?.settings.arguments;
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return <String, dynamic>{};
  }

  Future<void> _continueBooking(BuildContext context) async {
    if (_selected == null) return;
    final Map<String, dynamic> args = _args(context);
    await Navigator.pushNamed(
      context,
      "/booking/date",
      arguments: <String, dynamic>{
        ...args,
        "service_type": _selected,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Service Type")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingPageH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const StepHeader(currentStep: 3, totalSteps: 4),
            Text(
              "What service do you need?",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "Choose the type of service for your vehicle",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            ServiceTypeCard(
              title: "Basic Service",
              subtitle: "~2 hours",
              icon: Icons.build_rounded,
              bullets: const <String>[
                "Engine oil change",
                "Oil filter replacement",
                "Fluid top-up",
                "Safety checks",
              ],
              selected: _selected == "basic",
              onTap: () => setState(() => _selected = "basic"),
            ),
            const SizedBox(height: 12),
            ServiceTypeCard(
              title: "Major Service",
              subtitle: "~4 hours",
              icon: Icons.settings_rounded,
              bullets: const <String>[
                "Full inspection",
                "Brake check & adjustment",
                "Air filter replacement",
                "Spark plug replacement",
              ],
              selected: _selected == "major",
              onTap: () => setState(() => _selected = "major"),
            ),
            const Spacer(),
            AppButton(
              label: "Continue",
              enabled: _selected != null,
              onPressed: _selected == null ? null : () => _continueBooking(context),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
