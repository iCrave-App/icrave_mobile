import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/enhanced_settings_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class PushNotificationSettings extends StatelessWidget {
  const PushNotificationSettings({super.key});

  

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EnhancedSettingsController());
    
    final settingKeys = [
      'newMatches',
      'messages',
      'messageLikes',
      'theRoom',
      'blindDate',
      'newLikes',
      'offersPromotions',
    ];
    
    final settingTitles = [
      'New Matches',
      'Messages',
      'Message Likes',
      'The Room',
      'Blind Date',
      'New Likes',
      'Offers and Promotions',
    ];

    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Push Notification Settings"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                child: SettingsToggleField(
                  fieldTitle: 'Push Notifications',
                  initialValue: controller.pushNotifications.value,
                  onChanged: (value) {
                    controller.pushNotifications.value = value;
                    controller.updateNotificationSettings();
                  },
                ),
              ),
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: ListView.builder(
                    itemCount: settingTitles.length,
                    itemBuilder: (context, index) {
                      final key = settingKeys[index];
                      return Obx(() => SettingsToggleField(
                        fieldTitle: settingTitles[index],
                        initialValue: controller.notificationTypes[key] ?? false,
                        onChanged: controller.pushNotifications.value 
                          ? (value) {
                              controller.toggleNotificationType(key);
                              controller.updateNotificationSettings();
                            }
                          : null,
                      ));
                    },
                  ),
                ),
              ),
            ],
          )
      ),
    );
  }
}


