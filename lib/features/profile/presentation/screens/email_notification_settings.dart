import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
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
    
    padding: EdgeInsets.fromLTRB(12.w, 16.h, 24.w, 16.h),
    margin: EdgeInsets.only(bottom: 12.h),
    decoration: BoxDecoration(color:const Color.fromRGBO(243, 243, 243, 1),borderRadius: BorderRadius.circular(4.r)),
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
