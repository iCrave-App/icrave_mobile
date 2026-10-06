import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/controllers/blind_date_controller.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_form.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/speed_date_roulette_screen.dart';
import 'package:icrave_mobile/features/onboarding/presentation/utils.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/gender_icon_container.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onbaording_option.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_enums.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/render_crave_chips.dart';
import 'package:icrave_mobile/utils/widgets/text_button.dart';
import 'package:icrave_mobile/utils/widgets/tooltip_painter.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../auth/data/user_data.dart';
import '../../../dashboard/presentation/controllers/dashboard_controller.dart';

class BlindDateScreen extends StatefulWidget {
  static const String path = "/blinddatescreen";

  const BlindDateScreen({super.key});
  
  @override
  State<BlindDateScreen> createState() => _BlindDateScreenState();
}

class _BlindDateScreenState extends State<BlindDateScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();
  UserData userData = UserData.empty();

  bool _isRushActive = false;
  String _rushHeadline = '';
  String _rushDescription = '';
  int _activeQueueCount = 0;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<UserData>()) {
      userData = Get.find<UserData>();
    }
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 15),
    )..forward();

    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _fetchRushStatus();
  }

  Future<void> _fetchRushStatus() async {
    try {
      final api = Get.find<Api>();
      final res = await api.dio.get(CraveEndpoints.speedDateRushStatus);
      if (res.data != null && res.data['data'] != null && mounted) {
        final d = res.data['data'];
        setState(() {
          _isRushActive = d['isRushActive'] == true;
          _rushHeadline = d['headline'] ?? '';
          _rushDescription = d['description'] ?? '';
          _activeQueueCount = (d['activeQueueCount'] as num?)?.toInt() ?? 0;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
  
    return Scaffold(
      backgroundColor: CraveColors.black,
      body: Stack(
        children: [
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Transform.scale(
                scale: _scaleAnimation.value,
                child: Image.asset(
                  "${CraveConstants.baseImg}/blind_bg.jpeg",
                  width: double.infinity,
                  height: double.infinity,
                  fit: BoxFit.cover,
                ),
              );
            },
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [
                  0.0001,
                  0.2768,
                  0.4304,
                  0.6388,
                  0.7921,
                ],
                colors: [
                  Colors.transparent,
                  Colors.transparent,
                  Color.fromRGBO(22, 22, 22, 0.8),
                  Color(0xFF161616),
                  Color(0xFF161616),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  header(),
                  SizedBox(height: 12.h),
                  Text(
                    "Step into the unknown and embrace the excitement of meeting someone new! Whether it's sparks at first sight or a fun new connection, let curiosity lead the way.",
                    style: CraveTextStyles.body3(context).copyWith(
                      color: CraveColors.pinkColor,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 14.h),

                  // Craving Rush Status Banner
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _isRushActive
                            ? [const Color(0xFF3B0B1D), const Color(0xFF1E0710)]
                            : [const Color(0xFF221520), const Color(0xFF130B12)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14.r),
                      border: Border.all(
                        color: _isRushActive
                            ? const Color(0xFFFF2A54)
                            : const Color(0xFFFF2A54).withOpacity(0.35),
                        width: 1.2,
                      ),
                      boxShadow: _isRushActive
                          ? [
                              BoxShadow(
                                color: const Color(0xFFFF2A54).withOpacity(0.35),
                                blurRadius: 12,
                                offset: const Offset(0, 3),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(7.w),
                          decoration: BoxDecoration(
                            color: _isRushActive
                                ? const Color(0xFFFF2A54).withOpacity(0.2)
                                : Colors.white.withOpacity(0.08),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _isRushActive ? PhosphorIconsFill.fire : PhosphorIconsFill.clockCountdown,
                            color: _isRushActive ? const Color(0xFFFF2A54) : Colors.amberAccent,
                            size: 18.sp,
                          ),
                        ),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    _isRushActive ? "🔥 CRAVING HOUR IS LIVE" : "⚡ CRAVING HOUR",
                                    style: TextStyle(
                                      color: _isRushActive ? const Color(0xFFFF2A54) : Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (_isRushActive)
                                    Container(
                                      padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF2A54),
                                        borderRadius: BorderRadius.circular(6.r),
                                      ),
                                      child: Text(
                                        "2X MATCH",
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.sp,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              SizedBox(height: 2.h),
                              Text(
                                _isRushActive
                                    ? "$_activeQueueCount cravers online • Instant audio pairing"
                                    : (_rushDescription.isNotEmpty
                                        ? _rushDescription
                                        : "Scheduled speed windows with 2x match speed"),
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 11.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 14.h),
                  CraveButton(
                    onPressed: () {
                      NavigationService().push(page: SpeedDateRouletteScreen.path);
                    },
                    text: "3-Min Speed Date Roulette",
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    width: double.infinity,
                    height: 48.h,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: Colors.white38, width: 1.2),
                      color: Colors.white.withOpacity(0.08),
                    ),
                    child: TextButton(
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                      ),
                      onPressed: () async {
                        await blindDateCtrl.gotoBlindDateForm(userData);
                      },
                      child: Text(
                        "Classic Blind Date Form",
                        style: CraveTextStyles.body2(context).copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CraveTextButton(
                    onPressed: () {
                      if (Get.isRegistered<DashboardController>()) {
                        final dashCtrl = Get.find<DashboardController>();
                        dashCtrl.tabIndex.value = 1;
                        dashCtrl.dashBoardTabController.animateTo(1);
                      } else {
                        NavigationService().pop();
                      }
                    },
                    text: "No Thanks",
                  ),
                  SizedBox(height: 30.h),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

 
  Widget header() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          "${CraveConstants.baseImg}/blinddate2.png",
          width: 57.w,
          height: 50.h,
          fit: BoxFit.contain,
        ),
        SizedBox(width: 8.w),
        Text(
          "Blind Date",
          style: CraveTextStyles.title2(context).copyWith(
            color: CraveColors.white,
            fontWeight: FontWeight.w600,
            decoration: TextDecoration.none,
          ),
        ),
      ],
    );
  }
}
