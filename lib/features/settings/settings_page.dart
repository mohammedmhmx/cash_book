import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme_controller.dart';
import '../../app/locale_controller.dart';

class SettingsPage extends StatelessWidget {
  SettingsPage({super.key});

  final themeC = Get.find<ThemeController>();
  final localeC = Get.find<LocaleController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('settings'.tr)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Obx(() => SwitchListTile(
                  title: Text('theme'.tr),
                  value: themeC.isDark.value,
                  onChanged: (_) => themeC.toggle(),
                )),
            const SizedBox(height: 8),
            ListTile(
              title: Text('language'.tr),
              subtitle: Obx(() => Text(localeC.locale.value.languageCode)),
              trailing: const Icon(Icons.swap_horiz),
              onTap: () => localeC.toggle(),
            ),
          ],
        ),
      ),
    );
  }
}