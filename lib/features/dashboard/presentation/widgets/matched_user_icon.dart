import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class MatchedUserIcon extends StatelessWidget {
  String imgUrl;
  String userName;

  MatchedUserIcon({super.key, required this.imgUrl, required this.userName});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Column(
        mainAxisSize: MainAxisSize.min, // Adjusts the column size to fit its children
        children: [
          Text(
            userName,
            style: CraveTextStyles.body2(context).copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          Container(
            width: 160.w,
            height: 160.h,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: CachedNetworkImageProvider(imgUrl),
                fit: BoxFit.cover, // Ensures the image fills the circle
              ),
              border: Border.all(width: 2, color: Colors.white),
            ),
          ),

        ],
      ),
    );

  }
}
