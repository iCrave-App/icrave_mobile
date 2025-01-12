import 'package:get/get.dart';
import 'package:icrave_mobile/features/login/presentation/screens/main_login.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen1.dart';
import 'package:icrave_mobile/features/splashscreen/presentation/screens/splash_screen2.dart';


class CravePages{
 static List<GetPage> cravePages=[
   GetPage(
       name: SplashScreen1.path,
       page:() => const SplashScreen1()
   ),
   GetPage(
     name: SplashScreen2.path,
     page:() => const SplashScreen2()
   ),
   GetPage(
       name: MainLogin.path,
       page:() => const MainLogin()
   ),



  ];
}