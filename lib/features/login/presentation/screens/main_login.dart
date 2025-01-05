import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:icrave_mobile/core/constants/app_colors.dart';
import 'package:icrave_mobile/core/constants/app_constants.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/login/presentation/widgets/login_option_button.dart';

class SplashScreen2 extends StatefulWidget {
  const SplashScreen2({super.key});

  @override
  State<SplashScreen2> createState() => _SplashScreen2State();
}

class _SplashScreen2State extends State<SplashScreen2> {
  // List of images to alternate
  final List<String> _images = [
    'assets/image1.jpg',
    'assets/image2.jpg',
    'assets/image3.jpg',
  ];
  int _currentIndex = 0;
  late Timer _timer;


  @override
  void initState() {
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      setState(() {
        _currentIndex = (_currentIndex + 1) % _images.length;
      });
    });
    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image:  DecorationImage(
            image: AssetImage(
        _images[_currentIndex], // Path to your image
             // Makes the image cover the entire container
          ),fit: BoxFit.cover),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.vivid_red_orange
                  .withOpacity(0.1),
              AppColors.vivid_red_orange.withOpacity(0.7),
              AppColors.deep_maroon,
              AppColors.dark_red2,
              AppColors.black,
            ],
          ),
        ),
        child: Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  Container(
                            width: 171.w,
                            height: 64.h,
                            child: Image.asset(
                  "${AppAssets.baseImg}/app_icon_white.png",
                  fit: BoxFit.cover,
                            ),
                          ),
                  SizedBox(
                    height: 100.h,
                  ),
                  setUpLoginOptions(),
                  SizedBox(
                    height: 30.h,
                  ),
                  terms_conditions(),
                  SizedBox(
                    height: 20.h,
                  ),
                ],
              ),
            )),
      ),
    );
  }

  @override
  void dispose() {
    _timer.cancel(); // Cancel the timer when the widget is disposed
    super.dispose();
  }

  setUpLoginOptions(){
    return Column(
      children: [
        LoginOptionButton(name: "Sign in with Google", assetName: "${AppAssets.baseSvg}/google_ic.svg", action: (){}),
        SizedBox(height: 12.h,),
        LoginOptionButton(name: "Sign in with Facebook", assetName: "${AppAssets.baseSvg}/facebook_ic.svg", action: (){}),
        SizedBox(height: 12.h,),
        LoginOptionButton(name: "Sign in with Mobile Number", assetName: "${AppAssets.baseSvg}/phone_ic.svg", action: (){})
      ],
    );
  }

  terms_conditions(){

    return RichText(
      textAlign: TextAlign.center,
      text: TextSpan(
        text: 'Your privacy matters. Before signing in, please review our ',
        style: const TextStyle(color: AppColors.white, fontSize: 14),
        children: [
          TextSpan(
            text: 'Terms and Conditions',
            style: const TextStyle(
              color:AppColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Terms and Conditions page
                print('Terms and Conditions clicked');
              },
          ),
          const TextSpan(text: ', '),
          TextSpan(
            text: 'Privacy Policy',
            style: const TextStyle(
              color: AppColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Privacy Policy page
                print('Privacy Policy clicked');
              },
          ),
          const TextSpan(text: ', and '),
          TextSpan(
            text: 'Cookies Policy',
            style: const TextStyle(
              color: AppColors.white,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () {
                // Handle navigation to Cookies Policy page
                print('Cookies Policy clicked');
              },
          ),
          const TextSpan(
            text: ' to understand how we protect your data.',
          ),
        ],
      ),
    );




  }
}



