import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class MatchedChatField extends StatelessWidget {
  String userName;
  Function(String) chat;

  MatchedChatField({super.key, required this.userName, required this.chat});

  @override
  Widget build(BuildContext context) {
    TextEditingController chatController= TextEditingController();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(
        children: [
          Expanded(
            flex: 7,
            child: TextField(
              controller: chatController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Send $userName sweet message',
                hintStyle: CraveTextStyles.body1(context).copyWith(
                    fontSize: 14.sp, color: Colors.grey.withOpacity(0.7)),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.white, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.white, width: 2),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Colors.white, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ),
          SizedBox(
            width: 8.w,
          ),
          GestureDetector(
            onTap: (){
              chat(chatController.text);
              NavigationService().pop();
            },
            child: Expanded(
              child: Container(
                  height: 40.h,
                  width: 40.w,
                  decoration: BoxDecoration(
                      border: Border.all(color: CraveColors.white),
                      borderRadius: BorderRadius.circular(4.0)),
                  child: Center(
                    child: Icon(
                      PhosphorIcons.paperPlaneRight(PhosphorIconsStyle.fill),
                      color: CraveColors.white,
                    ),
                  )),
            ),
          )
        ],
      ),
    );
  }
}
