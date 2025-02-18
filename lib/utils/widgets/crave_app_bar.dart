import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

class CraveAppBar extends StatelessWidget  implements PreferredSizeWidget {

  final String title;
  final bool hasBackButton;

   CraveAppBar({
    required this.hasBackButton,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      automaticallyImplyLeading: hasBackButton ? true : false,
      iconTheme: const IconThemeData(color: CraveColors.dark_red),
      title: Text(
        title,
        style: CraveTextStyles.body2(context).copyWith(fontSize: 16.0, fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => Size.fromHeight(50.h);

}
