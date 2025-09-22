import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/notifications/presentation/controller/notifications_controller.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/app_setting_screen.dart';
import 'package:intl/intl.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../../../../utils/constants/crave_text_styles.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../data/notifications_model.dart';
import '../widgets/notification_widget.dart';

class NotificationScreen extends StatefulWidget {
  static const String path = "/notificationScreen";

  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationsController notificationsController =
      Get.find<NotificationsController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: CraveColors.white,
        elevation: 5,
        surfaceTintColor: Colors.transparent,
        shadowColor: CraveColors.red.withOpacity(0.2),
        leading: GestureDetector(
          onTap: () {
            NavigationService().pop();
          },
          child: Platform.isIOS
              ? const Icon(Icons.arrow_back_ios_new,
                  color: CraveColors.login_text_color)
              : const Icon(Icons.arrow_back),
        ),
        title: Text(
          "Notifications",
          style: CraveTextStyles.body2(context).copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 20,
            color: const Color(0xff161616),
          ),
        ),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20.0),
            child: GestureDetector(
              onTap: () {
                Get.to(const AppSettingScreen());
              },
              child: PhosphorIcon(
                PhosphorIcons.gear(),
                color: CraveColors.login_text_color,
              ),
            ),
          ),
        ],
      ),
      body: Obx(
        () {
          final grouped =
              _groupNotificationsByDate(notificationsController.notifications);
          return NotificationListener<ScrollNotification>(
            onNotification: (ScrollNotification scrollInfo) {
              if (scrollInfo.metrics.pixels >=
                      scrollInfo.metrics.maxScrollExtent - 300 &&
                  // scrollInfo.metrics.pixels <= 100 &&
                  !notificationsController.isLoadingMore.value &&
                  notificationsController.hasMore.value) {
                notificationsController.loadMoreNotifications();
              }
              return false;
            },
            child: Padding(
              padding: const EdgeInsets.only(
                  top: 30, left: 20, right: 20, bottom: 20.0),
              child: notificationsController.notifications.isEmpty
                  ? Center(child: _emptyState())
                  : ListView.builder(
                      itemCount: grouped.length + 1,
                      itemBuilder: (context, index) {
                        if (index == grouped.length) {
                          return Obx(
                              () => notificationsController.isLoadingMore.value
                                  ? const Center(
                                      child: Padding(
                                      padding: EdgeInsets.all(16.0),
                                      child: CircularProgressIndicator(
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                            CraveColors.red),
                                          strokeWidth: 2),
                                    ))
                                  : const SizedBox());
                        }
                        final group = grouped[index];
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                group['label'],
                                style: CraveTextStyles.body2(context).copyWith(
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xff161616).withOpacity(0.8),
                                ),
                              ),
                            ),
                            ...(group['items'] as List<NotificationModel>)
                                .map<Widget>((item) => Padding(
                                      padding:
                                          const EdgeInsets.only(bottom: 15.0),
                                      child: NotificationWidget(
                                        notification: item,
                                      ),
                                    ))
                                .toList()
                          ],
                        );
                      },
                    ),
            ),
          );
        },
      ),
    );
  }

  List<Map<String, dynamic>> _groupNotificationsByDate(
      List<NotificationModel> notifications) {
    final now = DateTime.now();
    final groupedMap = <String, List<NotificationModel>>{};

    for (var notif in notifications) {
      DateTime? date;

      try {
        date = DateTime.parse(notif.updatedAt);
      } catch (e) {
        continue;
      }
      final label = _getLabelForDate(date, now);
      groupedMap.putIfAbsent(label, () => []).add(notif);
    }

    return groupedMap.entries
        .map((e) => {
              'label': e.key,
              'items': e.value,
            })
        .toList();
  }

  String _getLabelForDate(DateTime date, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final dateToCompare = DateTime(date.year, date.month, date.day);

    if (dateToCompare == today) return "Today";
    if (dateToCompare == yesterday) return "Yesterday";

    return DateFormat("MMMM d").format(date); // e.g., July 19
  }

  // notificationTileWidget(NotificationModel notification) {

  // }

  Widget _emptyState() {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(height: 100),
        Image.asset("${CraveConstants.baseImg}/no_notifs.png", width: 240.w),
        Text(
          "No Notifications yet",
          style: CraveTextStyles.body2(context).copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: const Color(0xffD32F2F),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "Your notifications will show up here once received",
          style: CraveTextStyles.body2(context).copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w400,
            color: const Color(0xff161616),
          ),
        ),
      ],
    );
  }
}
