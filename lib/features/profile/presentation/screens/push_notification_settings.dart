import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/profile/presentation/screens/email_notification_settings.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class PushNotificationSettings extends StatelessWidget {

   // Toggle states for 8 settings
  List<bool> toggleValues = List.generate(7, (index) => true);

  List<String> settingTitles = [
    'New Matches',
    'Messages',
    'Messages Likes',
    'The Room',
    'Blind Date',
    'New Likes',
    'Offers and Promotions',
  ];

   PushNotificationSettings({super.key});

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveAppBar(hasBackButton: true, title: "Email Notification Settings"),
      body: Container(
        padding: EdgeInsets.symmetric(vertical:24.h,horizontal: 24.w ),
        child: ListView.builder(
          itemCount: settingTitles.length,
          itemBuilder: (context, index) {
            return SettingsToggleField(
              fieldTitle: settingTitles[index],
              //value: toggleValues[index],
              // onChanged: (newValue) {
              //   setState(() {
              //     toggleValues[index] = newValue;
              //   });
              // },
            );
          },
        ),
      ),
    );
  }
}


