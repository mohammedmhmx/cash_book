import 'package:get/get.dart';

import '../features/auth/login_page.dart';
import '../features/home/home_page.dart';
import '../features/transactions/add_transaction_page.dart';
import '../features/notebook/notebook_page.dart';
import '../features/calendar/calendar_page.dart';
import '../features/settings/settings_page.dart';
import '../features/backup/backup_restore_page.dart';
import '../features/export/export_page.dart';
import 'app_routes.dart';
import '../features/auth/splash_gate.dart';
import '../features/reports/reports_page.dart';

class AppPages {
  static final pages = [
    GetPage(name: AppRoutes.splash, page: () => const SplashGate()),
    GetPage(name: AppRoutes.login, page: () => LoginPage()),
    GetPage(name: AppRoutes.home, page: () => HomePage()),
    GetPage(name: AppRoutes.addTx, page: () => AddTransactionPage()),
    GetPage(name: AppRoutes.notebook, page: () => NotebookPage()),
    GetPage(name: AppRoutes.calendar, page: () => CalendarPage()),
    GetPage(name: AppRoutes.settings, page: () => SettingsPage()),
    GetPage(name: AppRoutes.backup, page: () => BackupRestorePage()),
    GetPage(name: AppRoutes.export, page: () => ExportPage()),
    GetPage(name: AppRoutes.reports, page: () => ReportsPage()),
  ];
}