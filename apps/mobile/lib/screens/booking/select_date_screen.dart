import "package:flutter/material.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/app_button.dart";
import "package:perodua_qms_mobile/widgets/step_header.dart";

class SelectDateScreen extends StatefulWidget {
  const SelectDateScreen({super.key});

  @override
  State<SelectDateScreen> createState() => _SelectDateScreenState();
}

class _SelectDateScreenState extends State<SelectDateScreen> {
  DateTime? _selected;

  bool _isSelectable(DateTime day) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(day.year, day.month, day.day);
    if (!d.isAfter(today)) {
      return false;
    }
    return day.weekday >= DateTime.monday && day.weekday <= DateTime.thursday;
  }

  DateTime get _firstDate => DateTime.now().add(const Duration(days: 1));

  DateTime get _lastDate => DateTime.now().add(const Duration(days: 60));

  void _letAppDecide() {
    var d = _firstDate;
    while (!_isSelectable(d) && d.isBefore(_lastDate.add(const Duration(days: 1)))) {
      d = d.add(const Duration(days: 1));
    }
    setState(() => _selected = d);
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>? ?? <String, dynamic>{};

    return Scaffold(
      appBar: AppBar(title: const Text("Choose Date")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.paddingPageH),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const StepHeader(currentStep: 4, totalSteps: 4),
            Text(
              "When would you like\nto bring your car in?",
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 4),
            Text(
              "Mon – Thu only · 60-day booking window",
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            AppButton(
              label: "Pick the earliest available date",
              variant: AppButtonVariant.outlined,
              onPressed: _letAppDecide,
            ),
            const SizedBox(height: 4),
            Expanded(
              child: Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: Theme.of(context).colorScheme.copyWith(
                        primary: AppTokens.primary,
                      ),
                ),
                child: CalendarDatePicker(
                  initialDate: _selected ?? _firstDate,
                  firstDate: _firstDate,
                  lastDate: _lastDate,
                  onDateChanged: (DateTime d) => setState(() => _selected = d),
                  selectableDayPredicate: _isSelectable,
                ),
              ),
            ),
            if (_selected != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTokens.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTokens.primary.withValues(alpha: 0.22)),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.check_circle_rounded, size: 16, color: AppTokens.primary),
                    const SizedBox(width: 8),
                    Text(
                      "${_selected!.weekdayName()}, ${_selected!.day} ${_monthName(_selected!.month)} ${_selected!.year}",
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppTokens.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              ),
            AppButton(
              label: "Confirm Date",
              enabled: _selected != null && _isSelectable(_selected!),
              onPressed: (_selected != null && _isSelectable(_selected!))
                  ? () {
                      Navigator.pushNamed(
                        context,
                        "/booking/confirm",
                        arguments: <String, dynamic>{...args, "scheduled_date": _selected},
                      );
                    }
                  : null,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

extension _DateFmt on DateTime {
  String weekdayName() {
    const names = <String>[
      "",
      "Monday",
      "Tuesday",
      "Wednesday",
      "Thursday",
      "Friday",
      "Saturday",
      "Sunday",
    ];
    return names[weekday];
  }
}

String _monthName(int m) {
  const names = <String>[
    "",
    "January",
    "February",
    "March",
    "April",
    "May",
    "June",
    "July",
    "August",
    "September",
    "October",
    "November",
    "December",
  ];
  return names[m];
}
