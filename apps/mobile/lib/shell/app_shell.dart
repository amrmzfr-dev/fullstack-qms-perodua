import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/proto/tabs/home_tab.dart";
import "package:perodua_qms_mobile/screens/proto/tabs/profile_tab.dart";
import "package:perodua_qms_mobile/screens/proto/tabs/queue_tab.dart";
import "package:perodua_qms_mobile/screens/proto/tabs/review_tab.dart";
import "package:perodua_qms_mobile/screens/proto/tabs/status_tab.dart";
import "package:perodua_qms_mobile/theme/proto_tokens.dart";

class AppShell extends StatefulWidget {
  const AppShell({super.key, this.initialIndex = 0});

  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _index;

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, 4);
  }

  void _goTo(int i) {
    setState(() => _index = i.clamp(0, 4));
  }

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color barBg = b == Brightness.dark ? ProtoTokens.bg1 : Colors.white;

    return Scaffold(
        backgroundColor: ProtoTokens.scaffoldBg(b),
        body: IndexedStack(
          index: _index,
          children: const <Widget>[
            ProtoHomeTab(),
            ProtoQueueTab(),
            ProtoStatusTab(),
            ProtoReviewTab(),
            ProtoProfileTab(),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: BoxDecoration(
            color: barBg,
            border: Border(top: BorderSide(color: ProtoTokens.divider(b))),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 72,
              child: Row(
                children: <Widget>[
                  _NavItem(
                    icon: Icons.home_rounded,
                    label: "Home",
                    selected: _index == 0,
                    onTap: () => _goTo(0),
                  ),
                  _NavItem(
                    icon: Icons.format_list_numbered_rounded,
                    label: "Queue",
                    selected: _index == 1,
                    onTap: () => _goTo(1),
                  ),
                  _NavItem(
                    icon: Icons.show_chart_rounded,
                    label: "Status",
                    selected: _index == 2,
                    onTap: () => _goTo(2),
                  ),
                  _NavItem(
                    icon: Icons.chat_bubble_outline_rounded,
                    label: "Review",
                    selected: _index == 3,
                    onTap: () => _goTo(3),
                  ),
                  _NavItem(
                    icon: Icons.person_rounded,
                    label: "Profile",
                    selected: _index == 4,
                    onTap: () => _goTo(4),
                  ),
                ],
              ),
            ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Brightness b = Theme.of(context).brightness;
    final Color inactive = ProtoTokens.textMuted(b);
    final Color active = ProtoTokens.green;
    final Color c = selected ? active : inactive;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 22, color: c),
            const SizedBox(height: 4),
            Text(
              label.toUpperCase(),
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
                color: c,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
