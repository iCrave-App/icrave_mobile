import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/widgets/crave_app_bar.dart';

class PushNotificationSettings extends StatelessWidget {

   // Toggle states for 8 settings
  List<bool> toggleValues = List.generate(7, (index) => false);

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
            return settingsToggleField(
              fieldTitle: settingTitles[index],
              value: toggleValues[index],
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



Widget settingsToggleField({
  required String fieldTitle,
  required bool value,
  //required Function(bool) onChanged,
}) {
  return Container(
    decoration: BoxDecoration(color:const Color.fromRGBO(243, 243, 243, 1),borderRadius: BorderRadius.circular(4.r)),
  
    margin: EdgeInsets.only(bottom: 12.h),
    padding: EdgeInsets.fromLTRB(12.w, 16.h, 24.w, 16.h),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          fieldTitle,
          style: TextStyle(
            fontWeight: FontWeight.w400,
            fontSize: 14.sp,
            color: const Color.fromRGBO(22, 22, 22, 0.87),
          ),
        ),
        Transform.scale(
          scale: 0.5,
          child: Switch(
            value: value,
            onChanged: (val){},
            activeColor: const Color.fromRGBO(211, 47, 47, 1),
          ),
        ),
      ],
    ),
  );
}
