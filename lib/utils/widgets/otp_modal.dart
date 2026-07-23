import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:pinput/pinput.dart';


class OtpModal extends StatelessWidget {
  final int pinlength;
  final TextEditingController? controller;
  final EdgeInsets? margin;
  final Function(String)? onChanged;
  final String errorMessage;
  final MainAxisAlignment fieldAlignment;
  final Function(String)? onSubmit;

  OtpModal({
    required this.pinlength,
    this.controller,
    this.margin,
    this.onChanged,
    this.onSubmit,
    this.fieldAlignment = MainAxisAlignment.spaceBetween,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {

   final fieldHeight=45.h;
   final fieldWidth=45.w;

    return Pinput(
      length: pinlength,
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmit,
      autofocus: true,
      mainAxisAlignment: fieldAlignment,
      keyboardType: TextInputType.number,
      defaultPinTheme: PinTheme(
        decoration: BoxDecoration(
          color: CraveColors.cont_bg_grey,
          borderRadius: BorderRadius.circular(10.0),
        ),
        textStyle: const TextStyle(color: CraveColors.black),
        height:fieldHeight,
        width: fieldWidth,
      ),
      errorText: errorMessage,
    );
  }
}