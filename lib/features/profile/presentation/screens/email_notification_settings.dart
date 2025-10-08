import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/enhanced_settings_controller.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class EmailNotificationSettings extends StatelessWidget {
  const EmailNotificationSettings({super.key});

  

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(EnhancedSettingsController());
    
    final settingKeys = [
      'newMatches',
      'messages',
      'theRoom',
      'blindDate',
      'offersPromotions',
    ];
    
    final settingTitles = [
      'New Matches',
      'Messages',
      'The Room',
      'Blind Date',
      'Offers and Promotions',
    ];

    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Email Notification Settings"),
      body: Obx(() => controller.isLoading.value 
        ? Center(child: CircularProgressIndicator(color: Colors.red))
        : Column(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
                child: SettingsToggleField(
                  fieldTitle: 'Email Notifications',
                  initialValue: controller.emailNotifications.value,
                  onChanged: (value) {
                    controller.emailNotifications.value = value;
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
                        initialValue: controller.emailNotificationTypes[key] ?? false,
                        onChanged: controller.emailNotifications.value 
                          ? (value) {
                              controller.toggleEmailNotificationType(key);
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


