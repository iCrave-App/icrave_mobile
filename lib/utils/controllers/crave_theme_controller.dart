import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/services/local_storage/storage_service.dart';



class CraveThemeController extends GetxController {
  Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  Rx<ThemeMode> tempThemeMode = ThemeMode.light.obs;

  Rx<Color> colorPalette = const Color(0xFF3DA9FC).obs;

  Rx<Color> colorValue = const Color(0xFF3DA9FC).obs;

  RxBool isDarkTheme(BuildContext context) {
    return (themeMode.value == ThemeMode.dark).obs;
  }

  RxString themeString = "".obs;

  RxBool hasChangesToSave = false.obs;

  void tempChangeThemeMode(String mode) {
    if (mode == "Dark Mode") {
      tempThemeMode.value = ThemeMode.dark;
    } else {
      tempThemeMode.value = ThemeMode.light;
    }
  }

  void setTempColorPalette(Color color) {
    colorValue.value = color;
  }

  void setTheme() {
    colorPalette.value = colorValue.value;
    StorageService().setColorPalette(colorPalette.value.value);

    setThemeMode();
/*
    showSnackbar(
      Get.context!,
      AppSnackBarStatus.success,
      message: "Changes saved",
      withCountdown: false,
      withCTA: false,
    );

 */
  }

  Future<ThemeMode> getThemeMode() async {
    String theme = await StorageService().getThemeMode();

    if (theme.isEmpty || theme == "null") {
      themeMode.value = ThemeMode.light;
    } else if (theme == "dark") {
      themeMode.value = ThemeMode.dark;
      tempThemeMode.value = ThemeMode.dark;
    } else {
      themeMode.value = ThemeMode.light;
      tempThemeMode.value = ThemeMode.light;
    }

    return themeMode.value;
  }

  setThemeString() async {
    String theme = await StorageService().getThemeMode();
    if (theme.isEmpty || theme == "null") {
      themeMode.value = ThemeMode.light;
      themeString.value = themeMode.value == ThemeMode.dark ? "Dark Mode" : "Light Mode";
    } else if (theme == "dark") {
      themeString.value = "Dark Mode";
    } else {
      themeString.value = "Light Mode";
    }
  }

  Future<Color> getColorPalette() async {
    int color = await StorageService().getColorPalette();

    if (color == 0) {
      colorPalette.value = const Color(0xFF3DA9FC);
      colorValue.value = const Color(0xFF3DA9FC);
    } else {
      colorPalette.value = Color(color);
      colorValue.value = Color(color);
    }
    return colorPalette.value;
  }

  void toggleThemeMode() {
    setThemeMode();
    update();
  }

  void setMode(String? val, {bool? isFinal = false}) async {
    themeMode.value = val == "Dark Mode" ? ThemeMode.dark : ThemeMode.light;
    if (isFinal!) {
      if (themeMode.value == ThemeMode.dark) {
        await StorageService().setColorPalette(colorPalette.value.value);
      }
      await StorageService().setThemeMode(themeMode.value.name);
    }
  }

  void setTemporaryThemeMode(String? val) {
    if (themeString.value == val) {
      hasChangesToSave.value = false;
    } else {
      hasChangesToSave.value = true;
    }
    tempThemeMode.value = val == "Dark Mode" ? ThemeMode.dark : ThemeMode.light;
    setMode(val);
  }

  saveChanges() {
    String mode = tempThemeMode.value == ThemeMode.dark ? "Dark Mode" : "Light Mode";
    setMode(mode, isFinal: true);
    themeString.value = mode;
    hasChangesToSave.value = false;
  }

  void setThemeMode() async {
    themeMode.value = tempThemeMode.value;
    if (themeMode.value == ThemeMode.dark) {
     // colorValue.value = ;
      //colorPalette.value = ;
      await StorageService().setColorPalette(colorPalette.value.value);
    }
    await StorageService().setThemeMode(themeMode.value.name);
    update();
  }

  resetSelections() async {
    if (hasChangesToSave.value) {
      await getThemeMode();
      hasChangesToSave.value = false;
    }
  }

  @override
  void onInit() {
    super.onInit();
    getThemeMode();
    getColorPalette();
  }
}


