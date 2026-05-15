import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/shared/select_branch_screen.dart";

class BookingSelectBranchScreen extends StatelessWidget {
  const BookingSelectBranchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SelectBranchScreen(mode: "booking");
  }
}
