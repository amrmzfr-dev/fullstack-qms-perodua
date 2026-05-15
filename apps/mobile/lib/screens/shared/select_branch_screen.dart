import "package:flutter/material.dart";
import "package:perodua_qms_mobile/models/booking.dart";
import "package:perodua_qms_mobile/models/branch.dart";
import "package:perodua_qms_mobile/services/api_service.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";
import "package:perodua_qms_mobile/widgets/branch_card.dart";
import "package:perodua_qms_mobile/widgets/step_header.dart";

class SelectBranchScreen extends StatefulWidget {
  const SelectBranchScreen({super.key, required this.mode});

  final String mode;

  @override
  State<SelectBranchScreen> createState() => _SelectBranchScreenState();
}

class _SelectBranchScreenState extends State<SelectBranchScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = "";
  Object? _error;
  bool _loading = true;
  List<Branch> _branches = <Branch>[];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await ApiService().getBranches();
      if (!mounted) return;
      setState(() {
        _branches = list;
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
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<Branch> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return _branches;
    return _branches
        .where((Branch b) => b.name.toLowerCase().contains(q) || b.state.toLowerCase().contains(q))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Branch")),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.paddingPageH,
              4,
              AppTokens.paddingPageH,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (widget.mode == "booking") const StepHeader(currentStep: 1, totalSteps: 4),
                TextField(
                  controller: _search,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.search_rounded, color: Theme.of(context).colorScheme.onSurfaceVariant, size: 20),
                    hintText: "Search branch or state…",
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear_rounded, size: 18, color: Theme.of(context).colorScheme.onSurfaceVariant),
                            onPressed: () {
                              _search.clear();
                              setState(() => _query = "");
                            },
                          )
                        : null,
                  ),
                  onChanged: (String v) => setState(() => _query = v),
                ),
                const SizedBox(height: 16),
                if (!_loading && _error == null)
                  Text(
                    "${_filtered.length} ${_filtered.length == 1 ? "branch" : "branches"} available",
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppTokens.primary));
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.error_outline_rounded, size: 36, color: Theme.of(context).colorScheme.error),
              ),
              const SizedBox(height: 16),
              Text(_error.toString(), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton.icon(
                onPressed: _fetch,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text("Try again"),
              ),
            ],
          ),
        ),
      );
    }
    final list = _filtered;
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.35),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded, size: 36, color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Text(
              "No branches found",
              style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.paddingPageH,
        4,
        AppTokens.paddingPageH,
        32,
      ),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (BuildContext context, int i) {
        final b = list[i];
        return BranchCard(
          branch: b,
          onTap: () {
            if (widget.mode == "booking") {
              Navigator.pushNamed(
                context,
                "/booking/car",
                arguments: <String, dynamic>{
                  "branch_id": b.id,
                  "branch_name": b.name,
                  "mode": "booking",
                },
              );
            } else if (widget.mode == "queue") {
              Booking? attached;
              final Object? raw = ModalRoute.of(context)?.settings.arguments;
              if (raw is Map<String, dynamic> && raw["booking"] is Booking) {
                attached = raw["booking"] as Booking;
              }
              Navigator.pushNamed(
                context,
                "/queue/confirm",
                arguments: <String, dynamic>{
                  "branch": b,
                  "booking": attached,
                },
              );
            }
          },
        );
      },
    );
  }
}
