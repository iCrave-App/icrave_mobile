import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:icrave_mobile/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:icrave_mobile/utils/utilities/date_utilities.dart';

import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_enums.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../blind_date/presentation/controllers/blind_date_controller.dart';
import '../../data/notifications_model.dart';

class NotificationWidget extends StatefulWidget {
  final NotificationModel notification;

  const NotificationWidget({super.key, required this.notification});

  @override
  State<NotificationWidget> createState() => _NotificationWidgetState();
}

class _NotificationWidgetState extends State<NotificationWidget> {
  final NotificationsController notificationsController =
      Get.find<NotificationsController>();
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.sizeOf(context);
    return Obx(() {
      final currentNotification = notificationsController.notifications
              .firstWhereOrNull((n) => n.id == widget.notification.id) ??
          widget.notification;

      return GestureDetector(
        onTap: () {
          notificationsController.tapNotification(currentNotification);
        },
        child: Container(
          decoration: BoxDecoration(
            color: currentNotification.read
                ? Color(0xffF8F8F8).withOpacity(0.5)
                : Color(0xffF3F3F3),
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                widget.notification.type ==
                            NotificationType.blindDateAccepted ||
                        widget.notification.type ==
                            NotificationType.blindDateDetails ||
                        widget.notification.type ==
                            NotificationType.blindDateFeedbackRequest ||
                        widget.notification.type ==
                            NotificationType.blindDateMatches ||
                        widget.notification.type ==
                            NotificationType.blindDateRequest
                    ? Image.asset(
                        "${CraveConstants.baseImg}/blind_date_notif.png",
                        height: 30.h,
                        width: 30.w,
                      )
                    : Container(
                        height: 30,
                        width: 30,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.black,
                        ),
                      ),
                SizedBox(width: 12.w),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: size.width * 0.67,
                      child: Text(
                        overflow: TextOverflow.clip,
                        widget.notification.content,
                        style: CraveTextStyles.body2(context).copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    Text(
                      overflow: TextOverflow.clip,
                      formatTimeAgo(widget.notification.updatedAt),
                      style: CraveTextStyles.body2(context).copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                      ),
                    )
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}
