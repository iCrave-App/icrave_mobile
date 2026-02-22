import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class ProfileItem extends StatelessWidget {
  final String name;
  final String imagePath;
  final bool isSearch;
  final bool isSelected;
  VoidCallback onTap;

  ProfileItem({
    required this.name,
    required this.imagePath,
    required this.isSelected,
    required this.onTap,
    this.isSearch = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasImage = imagePath.trim().isNotEmpty;
    return GestureDetector(
      onTap: onTap,
      child:  Column(
              children: [
                isSearch
                    ? Container(
                  width: 58.w,
                  height: 58.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: CraveColors.dark_red.withOpacity(0.1),
                  ),
                  child: Center(
                    child: SvgPicture.asset(
                      "${CraveConstants.baseSvg}/MagnifyingGlass.svg",
                      width: 17.w,
                      height: 17.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
                    :  Container(
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                          width: isSelected ? 3 : 0,
                          color: CraveColors.dark_red)),
                  child: CircleAvatar(
                    radius: 32.r,
                    backgroundColor: CraveColors.dark_red.withOpacity(0.1),
                    backgroundImage:
                        hasImage ? CachedNetworkImageProvider(imagePath) : null,
                    child: hasImage
                        ? null
                        : Icon(
                            Icons.person,
                            color: CraveColors.dark_red.withOpacity(0.6),
                          ),
                  ),
                ),
                SizedBox(height: 8.h),
                Text(name,
                    style: CraveTextStyles.body2(context).copyWith(
                        fontSize: 12.sp, color: CraveColors.dark_red)),
              ],
            ),
    );
  }
}
