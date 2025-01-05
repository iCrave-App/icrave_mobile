import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/core/constants/app_colors.dart';
import 'package:icrave_mobile/core/constants/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
    body:
    Container(
      decoration: const BoxDecoration(
        image: const DecorationImage(
      image: AssetImage('${AppAssets.baseImg}/icrave_bg_img.jpeg'), // Path to your image
      fit: BoxFit.cover, // Makes the image cover the entire container
    ),
      ),
      child: Center(
        child: SvgPicture.asset(
          "${AppAssets.baseSvg}/app_icon_red.svg",
      ),
      ),
    ),
    );
  }
}
