import 'package:flutter/material.dart';
import 'package:get/get_navigation/src/root/get_material_app.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen1.dart';

void main() {

  WidgetsFlutterBinding.ensureInitialized();

  runApp(App());
}

class App extends StatelessWidget {


  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    /*
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ICRAVE',
      themeMode: ,
      theme:,
      darkTheme: ,
      navigatorKey: ,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme:,
      getPages: ,
      home: const SplashScreen(),
    );
    */

    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ICRAVE',
      home: const SplashScreen(),
    );

  }
}

