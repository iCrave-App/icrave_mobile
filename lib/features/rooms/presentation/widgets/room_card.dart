import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/widgets/app_button.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class RoomCard extends StatelessWidget {
  String title;
  int cravers;
  VoidCallback onTap;
  String iconUrl;
  double width;
  double height;

  RoomCard(
      {
        required this.title,
      required this.cravers,
      required this.iconUrl,
      required this.onTap,
      required this.width,
      required this.height,
      super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 166.h,
      padding: const EdgeInsets.only(top: 18.0, left: 18.0, right: 18.0),
      decoration: BoxDecoration(
        color: CraveColors.dark_red.withOpacity(0.1),
        borderRadius: const BorderRadius.all(Radius.circular(10.0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: CraveTextStyles.caption1(context)
                    .copyWith(fontWeight: FontWeight.w600, fontSize: 12.sp),
              ),
              buildNetworkIcon(iconUrl)
            ],
          ),
          SizedBox(
            height: 6.h,
          ),
          Row(
            children: [
              SvgPicture.asset(
                "${CraveConstants.baseSvg}/users.svg",
                width: 16.w,
                height: 16.h,
              ),
              SizedBox(
                width: 4.w,
              ),
              Text(
                "$cravers Cravers",
                style: CraveTextStyles.caption1(context).copyWith(
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 26.h,
          ),
          SizedBox(
              height: 20.h,
              width: 110.w,
              child: CraveButton(
                onPressed:  onTap,
                text: "Join Room",
                textStyle: CraveTextStyles.caption1(context).copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors
                      .white, // Text color white to contrast with gradient
                ),
              ))
        ],
      ),
    );
  }
}



Widget buildNetworkIcon(String iconUrl, {double size = 24}) {
  return CachedNetworkImage(
    imageUrl: iconUrl,
    width: size,
    height: size,
   // color: CraveColors.dark_red, // Optional tint
    placeholder: (context, url) => Icon(
      PhosphorIcons.image(PhosphorIconsStyle.light),
      size: size,
      color: CraveColors.dark_red.withOpacity(0.5),
    ),
    errorWidget: (context, url, error) => Icon(
      PhosphorIcons.warningCircle(PhosphorIconsStyle.light),
      size: size,
      color: CraveColors.dark_red,
    ),
    fit: BoxFit.contain,
  );
}
