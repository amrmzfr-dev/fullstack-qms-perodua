import "package:flutter/material.dart";
import "package:perodua_qms_mobile/models/car_model.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/app_button.dart";
import "package:perodua_qms_mobile/widgets/car_model_card.dart";
import "package:perodua_qms_mobile/widgets/step_header.dart";

class SelectCarScreen extends StatefulWidget {
  const SelectCarScreen({super.key});

  @override
  State<SelectCarScreen> createState() => _SelectCarScreenState();
}

class _SelectCarScreenState extends State<SelectCarScreen> {
  String? _selectedId;
  Object? _error;
  bool _loading = true;
  List<CarModel> _models = <CarModel>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService().getCarModels();
      if (!mounted) return;
      setState(() {
        _models = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;
    final branchId = args?["branch_id"] as String? ?? "";
    final branchName = args?["branch_name"] as String? ?? "";

    return Scaffold(
      appBar: AppBar(title: const Text("Your Car")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingPageH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const StepHeader(currentStep: 2, totalSteps: 4),
            Text(
              "Select your Perodua model",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "Tap the card to select your car",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            Expanded(child: _body()),
            const SizedBox(height: 12),
            AppButton(
              label: "Continue",
              enabled: _selectedId != null,
              onPressed: _selectedId == null
                  ? null
                  : () {
                      final car = _models.firstWhere((CarModel m) => m.id == _selectedId);
                      Navigator.pushNamed(
                        context,
                        "/booking/service",
                        arguments: <String, dynamic>{
                          "branch_id": branchId,
                          "branch_name": branchName,
                          "car_model_id": car.id,
                          "car_name": car.name,
                          "mode": "booking",
                        },
                      );
                    },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTokens.primary));
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppTokens.statusCancelled.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.error_outline_rounded, size: 36, color: AppTokens.statusCancelled),
            ),
            const SizedBox(height: 16),
            Text(_error.toString(), textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text("Try again"),
            ),
          ],
        ),
      );
    }
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.0,
      ),
      itemCount: _models.length,
      itemBuilder: (BuildContext context, int i) {
        final m = _models[i];
        return CarModelCard(
          name: m.name,
          selected: _selectedId == m.id,
          onTap: () => setState(() => _selectedId = m.id),
        );
      },
    );
  }
}
