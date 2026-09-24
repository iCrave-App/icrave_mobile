import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

import '../../features/dashboard/presentation/screens/dashboard.dart';
import '../services/navigation_service.dart';

class CraveRoundedAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String headerText;
  final String? subText;
  final Widget? appBarWidget;
  final VoidCallback? onLogoTap;

  const CraveRoundedAppBar({
    Key? key,
    required this.headerText,
    this.subText,
    this.appBarWidget,
    this.onLogoTap,
  }) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(136.h);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      elevation: 0,
      flexibleSpace: _buildFlexibleSpace(),
    );
  }

  Widget _buildFlexibleSpace() {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(20),
        bottomRight: Radius.circular(20),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildBackgroundImage(),
          _buildOverlay(),
          _buildContent(),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage() {
    return Image.asset(
      "${CraveConstants.baseImg}/rounded_app_bar_bg.jpeg",
      fit: BoxFit.cover,
      width: double.infinity,
    );
  }

  Widget _buildOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: CraveColors.dark_red.withOpacity(0.9),
      ),
    );
  }

  Widget _buildContent() {
    return SafeArea(
      bottom: false,
      child: Builder(
        builder: (context) => Padding(
          padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 14.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildHeader(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTitle(context),
                  if (subText != null) ...[
                    SizedBox(height: math.min(4.h, 4)),
                    _buildSubtitle(context),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildLogo(),
        if (appBarWidget != null) _buildAppBarWidget(),
      ],
    );
  }

  Widget _buildLogo() {
    return GestureDetector(
      onTap: onLogoTap ?? () => NavigationService().push(page: DashboardScreen.path),
      child: Image.asset(
        "${CraveConstants.baseImg}/app_icon_white.png",
        width: 57.w,
        height: 22.h,
      ),
    );
  }

  Widget _buildAppBarWidget() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 17.w),
      child: appBarWidget!,
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      headerText,
      style: CraveTextStyles.headLine1(context).copyWith(
        fontSize: math.min(20.sp, 20),
        fontWeight: FontWeight.w600,
        color: Colors.white,
        height: 1.2,
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    return Text(
      subText!,
      style: CraveTextStyles.caption1(context).copyWith(
        fontSize: math.min(12.sp, 12),
        fontWeight: FontWeight.w400,
        color: Colors.white,
        height: 1.2,
      ),
    );
  }
}
