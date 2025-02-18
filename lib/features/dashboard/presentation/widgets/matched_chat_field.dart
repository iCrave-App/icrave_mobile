import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class MatchedChatField extends StatelessWidget {
  String userName;
  Function(String) chat;

  MatchedChatField({super.key, required this.userName, required this.chat});

  @override
  Widget build(BuildContext context) {
    /*
    return  Container(
      height: 90.h,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: TextEditingController(),
              decoration: InputDecoration(
                hintText: "Send $userName a sweet message",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ],
      ),
    );

     */

    return  Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: TextField(
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white,
          hintText: 'Send Charlie sweet message',
          hintStyle: CraveTextStyles.body1(context).copyWith(
            fontSize: 14.sp,
            color: Colors.grey.withOpacity(0.7)
          ),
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
          suffixIcon: TextButton(
            onPressed: () {
              // Add your send action here
            },
            style: TextButton.styleFrom(
              foregroundColor: CraveColors.dark_red,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
            child: const Text('Send'),
          ),
        ),
      ),
    );


  }
}
