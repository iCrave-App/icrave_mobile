import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/rooms/data/rooms_response.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class RoomListTile extends StatelessWidget {
  final ChatRoom room;
  final VoidCallback onTap;

  const RoomListTile({
    super.key,
    required this.room,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Avatar Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12.r),
            child: SizedBox(
              width: 60.w,
              height: 60.h,
              child: room.avatar.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: room.avatar,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: CraveColors.reddish_orange.withOpacity(0.1),
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: CraveColors.reddish_orange.withOpacity(0.1),
                        child: Icon(
                          Icons.group,
                          color: CraveColors.dark_red,
                          size: 30.sp,
                        ),
                      ),
                    )
                  : Container(
                      color: CraveColors.reddish_orange.withOpacity(0.1),
                      child: Icon(
                        Icons.group,
                        color: CraveColors.dark_red,
                        size: 30.sp,
                      ),
                    ),
            ),
          ),
          SizedBox(width: 12.w),
          // Info Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        room.roomName,
                        style: CraveTextStyles.body1(context).copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 15.sp,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (room.isLiveStageActive) ...[
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF2A54), Color(0xFFFF6584)],
                          ),
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2A54).withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6.w,
                              height: 6.h,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 4.w),
                            Text(
                              "LIVE",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9.sp,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
                if (room.isLiveStageActive && room.liveStageTitle.isNotEmpty) ...[
                  SizedBox(height: 3.h),
                  Text(
                    "🎙️ ${room.liveStageTitle}",
                    style: TextStyle(
                      color: CraveColors.primaryColor,
                      fontSize: 11.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (room.category.name.isNotEmpty) ...[
                  SizedBox(height: 4.h),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      color: CraveColors.reddish_orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Text(
                      room.category.name,
                      style: CraveTextStyles.caption1(context).copyWith(
                        color: CraveColors.dark_red,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                SizedBox(height: 4.h),
                Text(
                  room.description.isNotEmpty
                      ? room.description
                      : "Join to start chatting with cravers!",
                  style: CraveTextStyles.body3(context).copyWith(
                    color: Colors.grey[600],
                    fontSize: 12.sp,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Row(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 14.sp,
                      color: CraveColors.dark_red,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      "${room.memberCount} cravers",
                      style: CraveTextStyles.caption1(context).copyWith(
                        color: Colors.grey[700],
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          // Action Button
          ElevatedButton(
            onPressed: onTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: CraveColors.dark_red,
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
              elevation: 0,
            ),
            child: Text(
              room.isMember ? "Enter" : "Join",
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
