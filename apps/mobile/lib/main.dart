import "package:flutter/material.dart";
import "package:perodua_qms_mobile/screens/booking/booking_confirm_screen.dart";
import "package:perodua_qms_mobile/screens/booking/select_branch_screen.dart";
import "package:perodua_qms_mobile/screens/booking/select_car_screen.dart";
import "package:perodua_qms_mobile/screens/booking/select_date_screen.dart";
import "package:perodua_qms_mobile/screens/proto/appointment_screen.dart";
import "package:perodua_qms_mobile/screens/proto/login_screen.dart";
import "package:perodua_qms_mobile/screens/proto/my_cars_screen.dart";
import "package:perodua_qms_mobile/screens/proto/notifications_screen.dart";
import "package:perodua_qms_mobile/screens/proto/rewards_screen.dart";
import "package:perodua_qms_mobile/screens/queue/location_detect_screen.dart";
import "package:perodua_qms_mobile/screens/queue/queue_confirm_screen.dart";
import "package:perodua_qms_mobile/screens/queue/queue_select_branch_screen.dart";
import "package:perodua_qms_mobile/screens/queue_status_screen.dart";
import "package:perodua_qms_mobile/screens/shared/select_service_screen.dart";
import "package:perodua_qms_mobile/shell/app_shell.dart";
import "package:perodua_qms_mobile/theme/app_theme.dart";

void main() {
  runApp(const PerodualQmsApp());
}

class PerodualQmsApp extends StatelessWidget {
  const PerodualQmsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Perodua QMS",
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      initialRoute: "/login",
      routes: <String, WidgetBuilder>{
        "/login": (BuildContext context) => const LoginScreen(),
        "/main": (BuildContext context) => const AppShell(),
        "/notifications": (BuildContext context) => const NotificationsScreen(),
        "/appointment": (BuildContext context) => const AppointmentScreen(),
        "/rewards": (BuildContext context) => const RewardsScreen(),
        "/my-cars": (BuildContext context) => const MyCarsScreen(),
        "/booking/branch": (BuildContext context) => const BookingSelectBranchScreen(),
        "/booking/car": (BuildContext context) => const SelectCarScreen(),
        "/booking/service": (BuildContext context) => const SelectServiceScreen(),
        "/booking/date": (BuildContext context) => const SelectDateScreen(),
        "/booking/confirm": (BuildContext context) => const BookingConfirmScreen(),
        "/queue/detecting": (BuildContext context) => const LocationDetectScreen(),
        "/queue/confirm": (BuildContext context) => const QueueConfirmScreen(),
        "/queue/select-branch": (BuildContext context) => const QueueSelectBranchScreen(),
        "/queue/status": (BuildContext context) => const QueueStatusScreen(),
      },
    );
  }
}
