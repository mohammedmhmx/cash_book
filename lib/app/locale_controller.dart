import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter/material.dart';

class LocaleController extends GetxController {
  final _box = GetStorage();
  final locale = const Locale('ar').obs;

  @override
  void onInit() {
    final code = _box.read('lang') ?? 'ar';
    locale.value = Locale(code);
    Get.updateLocale(locale.value);
    super.onInit();
  }

  void toggle() {
    locale.value = (locale.value.languageCode == 'ar') ? const Locale('en') : const Locale('ar');
    _box.write('lang', locale.value.languageCode);
    Get.updateLocale(locale.value);
  }
}