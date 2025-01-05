import 'dart:ui';

import 'package:get/get.dart';

class LanguageController extends GetxController {
  Locale kDefaultLocale = const Locale('en');

  void changeLanguage(LanguageOptions option) {
    if (option == LanguageOptions.spanish) {
      Get.updateLocale(const Locale('es'));
    } else if (option == LanguageOptions.french) {
      Get.updateLocale(const Locale('fr'));
    } else {
      Get.updateLocale(const Locale('en'));
    }
  }
}

enum LanguageOptions { english, spanish, french }
