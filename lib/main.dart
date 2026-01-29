import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'app/app_theme.dart';
import 'app/app_pages.dart';
import 'app/app_routes.dart';
import 'app/bindings.dart';
import 'app/theme_controller.dart';
import 'app/locale_controller.dart';
import 'app/translations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const CashBookApp());
}

class CashBookApp extends StatelessWidget {
  const CashBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeC = Get.put(ThemeController(), permanent: true);
    final localeC = Get.put(LocaleController(), permanent: true);

    return Obx(
      () => GetMaterialApp(
        debugShowCheckedModeBanner: false,

        // Bindings / Localization
        initialBinding: InitialBindings(),
        translations: AppTranslations(),
        locale: localeC.locale.value,
        fallbackLocale: const Locale('en'),

        // Theme (Modern classic)
        themeMode: themeC.isDark.value ? ThemeMode.dark : ThemeMode.light,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),

        // Routing
        initialRoute: AppRoutes.splash,
        getPages: AppPages.pages,
      ),
    );
  }
}