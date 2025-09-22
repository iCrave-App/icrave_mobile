import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field.dart';
import 'package:icrave_mobile/features/profile/presentation/widgets/settings_toggle_field_widget.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class EmailNotificationSettings extends StatelessWidget {

   // Toggle states for 8 settings
  List<bool> toggleValues = List.generate(5, (index) => false);

  List<String> settingTitles = [
    'New Matches',
    'Messages',
    'The Room',
    'Blind Date',
    'Offers and Promotions',
  ];

   EmailNotificationSettings({super.key});

  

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
             // value: toggleValues[index],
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


