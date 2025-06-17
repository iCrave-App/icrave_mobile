import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../utils/services/navigation_service.dart';

class SettingsAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const SettingsAppbar({Key? key, required this.title}) : super(key: key);

  @override
  Size get preferredSize => Size.fromHeight(97.h);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(24),
        bottomRight: Radius.circular(24),
      ),
      child: Container(
        height: preferredSize.height,
        decoration: BoxDecoration(
          color: Colors.red[700],
          image: DecorationImage(
            image: AssetImage('assets/images/rounded_app_bar_bg.jpeg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(
              Colors.red.withOpacity(0.2),
              BlendMode.dstATop,
            ),
          ),
        ),
        padding: EdgeInsets.only(left: 24.w, bottom: 24.w, top: 34.h),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () {
                NavigationService().pop();
              },
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
            SizedBox(width: 12.w),
            Text(
              title,
              style: TextStyle(
                color: Colors.white,
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
