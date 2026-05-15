import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/shared/select_branch_screen.dart";

class QueueSelectBranchScreen extends StatelessWidget {
  const QueueSelectBranchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectBranchScreen(mode: "queue");
  }
}
