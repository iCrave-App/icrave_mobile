import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_endpoints.dart';
import '../controllers/splash_screen_controller.dart';
import '../../../../utils/services/local_storage/secure_storage_service.dart';

class SplashScreen extends StatefulWidget {
  static const String path = "/splashScreen";
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  SplashScreenController splashCtrl = Get.find<SplashScreenController>();
  final PageController _pageController = PageController();

  bool _iconDroppedTo75 = false;
  bool _iconBouncedToCenter = false;
  bool _iconScaled3x = false;

  bool _iconExpandedToFull = false;
  bool _fadeInColoredBackground = false;

  bool _showPage4Icon = false;
  bool _showPage5Icon = false;
  bool _showGetStarted = false;
  bool _shouldShowGetStartedButton = true;
  final SecureStorageService _storageService = SecureStorageService();

  @override
  void initState() {
    super.initState();
    _warmUpBackend();
    _startAnimationSequence();
  }

  void _warmUpBackend() {
    HttpClient()
        .getUrl(Uri.parse('${CraveEndpoints.baseUrl}/health'))
        .then((req) => req.close())
        .ignore();
  }

  void _startAnimationSequence() async {
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    _pageController.jumpToPage(1);

    await Future.delayed(const Duration(milliseconds: 100));
    if (!mounted) return;
    setState(() => _iconDroppedTo75 = true);

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _iconBouncedToCenter = true);

    await Future.delayed(const Duration(milliseconds: 300));
    if (!mounted) return;
    setState(() => _iconScaled3x = true);

    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      _iconExpandedToFull = true;
      _fadeInColoredBackground = true;
    });

    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    _pageController.jumpToPage(2);

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _showPage4Icon = true);

    await Future.delayed(const Duration(seconds: 4));
    if (!mounted) return;
    setState(() => _showPage5Icon = true);

    final hasLoggedIn = await _hasLoggedInBefore();
    if (!mounted) return;
    setState(() => _shouldShowGetStartedButton = !hasLoggedIn);

    if (!hasLoggedIn) {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return;
      setState(() => _showGetStarted = true);
    }

    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    splashCtrl.loadSecondSplash();
  }

  Future<bool> _hasLoggedInBefore() async {
    try {
      return await _storageService.getBooleanValue(CraveConstants.hasLoggedIn);
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _buildWhiteScreen(),
          _buildDropAndScaleIconScreen(),
          _buildFinalGradientScreen(),
        ],
      ),
    );
  }

  Widget _buildWhiteScreen() => Container(color: CraveColors.white);

  Widget _buildDropAndScaleIconScreen() {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    double top;

    if (_iconExpandedToFull) {
      top = 0;
    } else if (_iconBouncedToCenter) {
      top = (screenHeight / 2) - (80.56.h / 2);
    } else if (_iconDroppedTo75) {
      top = screenHeight * 0.75 - (80.56.h / 2);
    } else {
      top = 0;
    }

    double left = (screenWidth / 2) - (81.25.w / 2);

    double scale;
    if (_iconExpandedToFull) {
      scale = 20.0;
    } else if (_iconScaled3x) {
      scale = 3.0;
    } else {
      scale = 1.0;
    }

    return Stack(
      children: [
        // Gradient background fading in
        AnimatedOpacity(
          duration: const Duration(milliseconds: 800),
          opacity: _fadeInColoredBackground ? 1.0 : 0.0,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  CraveColors.reddish_orange.withOpacity(0.96),
                  CraveColors.dark_red.withOpacity(0.96),
                ],
              ),
            ),
          ),
        ),

        // Expanding icon on top of everything
        AnimatedPositioned(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          top: top,
          left: left,
          child: AnimatedScale(
            duration: const Duration(milliseconds: 800),
            scale: scale,
            curve: _iconExpandedToFull ? Curves.easeInOut : Curves.elasticOut,
            child: Image.asset(
              "${CraveConstants.baseImg}/splash_love.png",
              height: 80.56.h,
              width: 81.25.w,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinalGradientScreen() {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            CraveColors.reddish_orange.withOpacity(0.96),
            CraveColors.dark_red.withOpacity(0.96),
          ],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (_showPage5Icon)
            AnimatedOpacity(
              duration: const Duration(milliseconds: 600),
              opacity: 1.0,
              child: Image.asset(
                "${CraveConstants.baseImg}/app_icon_white.png",
                height: 100.h,
                width: 231.w,
              ),
            )
          else if (_showPage4Icon)
            Image.asset(
              "${CraveConstants.baseImg}/icrave_001.png",
              height: 171.22.h,
              width: 141.w,
            ),

          // if (_showPage4Icon)
          //   Image.asset(
          //     "${CraveConstants.baseImg}/icrave_001.png",
          //     height: 171.22.h,
          //     width: 141.w,
          //   ),
          // if (_showPage5Icon)
          //   AnimatedOpacity(
          //     duration: const Duration(milliseconds: 600),
          //     opacity: _showPage5Icon ? 1.0 : 0.0,
          //     child: Image.asset(
          //       "${CraveConstants.baseImg}/app_icon_white.png",
          //       height: 100.h,
          //       width: 231.w,
          //     ),
          //   ),
          if (_showGetStarted && _shouldShowGetStartedButton)
            Positioned(
              bottom: 40.h,
              left: 0,
              right: 0,
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 600),
                opacity: _showGetStarted ? 1.0 : 0.0,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: SizedBox(
                    height: 40.h,
                    child: Container(
                      decoration: BoxDecoration(
                        color: CraveColors.white,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "Get Started",
                              style: TextStyle(
                                color: CraveColors.login_text_color,
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: CraveColors.login_text_color,
                              size: 16.sp,
                            ),
                            // ArrowTrailAnimation(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class ArrowTrailAnimation extends StatefulWidget {
  const ArrowTrailAnimation({super.key});

  @override
  State<ArrowTrailAnimation> createState() => _ArrowTrailAnimationState();
}

class _ArrowTrailAnimationState extends State<ArrowTrailAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _firstArrowOpacity;
  late Animation<double> _secondArrowOpacity;
  late Animation<double> _thirdArrowOpacity;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _firstArrowOpacity = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 80),
    ]).animate(
        CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.33)));

    _secondArrowOpacity = TweenSequence([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 60),
    ]).animate(
        CurvedAnimation(parent: _controller, curve: const Interval(0.1, 0.66)));

    _thirdArrowOpacity = TweenSequence([
      TweenSequenceItem(tween: ConstantTween(0.0), weight: 40),
      TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 40),
    ]).animate(
        CurvedAnimation(parent: _controller, curve: const Interval(0.33, 1.0)));

    _slideAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0.2, 0),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildArrow(Animation<double> opacity) {
    return FadeTransition(
      opacity: opacity,
      child: SlideTransition(
        position: _slideAnimation,
        child: Icon(
          Icons.arrow_forward_ios,
          color: CraveColors.login_text_color,
          size: 20.sp,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildArrow(_firstArrowOpacity),
        const SizedBox(width: 4),
        _buildArrow(_secondArrowOpacity),
        const SizedBox(width: 4),
        _buildArrow(_thirdArrowOpacity),
      ],
    );
  }
}
