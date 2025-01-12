import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:icrave_mobile/features/login/presentation/screens/birthday.dart';
import 'package:icrave_mobile/features/login/presentation/screens/education_bg.dart';
import 'package:icrave_mobile/features/login/presentation/screens/email_screen.dart';
import 'package:icrave_mobile/features/login/presentation/screens/first_name.dart';
import 'package:icrave_mobile/features/login/presentation/screens/gender.dart';
import 'package:icrave_mobile/features/login/presentation/screens/get_started.dart';
import 'package:icrave_mobile/features/login/presentation/screens/interest_type.dart';
import 'package:icrave_mobile/features/login/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen1.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/controllers/crave_connect_controller.dart';
import 'package:icrave_mobile/utils/controllers/crave_theme_controller.dart';
import 'package:icrave_mobile/utils/routes/crave_pages.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/theme/themes.dart';

void main() {

  WidgetsFlutterBinding.ensureInitialized();

  runApp(App());
}

class App extends StatelessWidget {

  App({super.key});


  final connectivityController = Get.put(CraveConnectController(), permanent: true);
  final controller = Get.put(CraveThemeController(), permanent: true);


  @override
  Widget build(BuildContext context) {

    return ScreenUtilInit(
      designSize: const Size(360, 690),
      minTextAdapt: true,
      splitScreenMode: true,
      child: GetMaterialApp(
        builder: (context, child){
          final mediaQueryData = MediaQuery.of(context);
          final scale = mediaQueryData.textScaler
              .clamp(minScaleFactor: 1.0, maxScaleFactor: 1.0);
          return MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: scale, boldText: false),
            child: child!,
          );
        },
        debugShowCheckedModeBanner: false,
        title: 'ICRAVE',
        themeMode: controller.themeMode.value,
        theme:  lightTheme(context),
        darkTheme: darkTheme(context),
        getPages: CravePages.cravePages,
        navigatorKey: NavigationService().navigatorKey,
       home:   InterestType(),
      ),
    );

  }
}



