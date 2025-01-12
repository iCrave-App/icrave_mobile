import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/theme/theme_extensions.dart';

class CraveTextStyles{

  static TextStyle headLine1(BuildContext context) => TextStyle(
  fontSize: 96.sp,
  height: (120 / 96).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle headLine2(BuildContext context) => TextStyle(
  fontSize: 72.sp,
  height: (88 / 72).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle headLine3(BuildContext context) => TextStyle(
  fontSize: 48.sp,
  height: (56 / 48).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle title1(BuildContext context) => TextStyle(
  fontSize: 32.sp,
  height: (38 / 32).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle title2(BuildContext context) => TextStyle(
  fontSize: 24.sp,
  height: (28 / 24).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle title3(BuildContext context) => TextStyle(
  fontSize: 18.sp,
  height: (22 / 18).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle body1(BuildContext context) => TextStyle(
  fontSize: 16.sp,
  height: (20 / 16).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle body2(BuildContext context) => TextStyle(
  fontSize: 14.sp,
  height: (16 / 14).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w500,
  fontFamily: "Inter");

  static TextStyle body3(BuildContext context) => TextStyle(
  fontSize: 13.sp,
  height: (16 / 14).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.normal,
  fontFamily: "Inter");

  static TextStyle caption1(BuildContext context) =>
  TextStyle(fontSize: 12.sp, height: (14 / 12).h, fontWeight: FontWeight.w500, fontFamily: "Inter");

  static TextStyle caption2(BuildContext context) => TextStyle(
  fontSize: 10.sp,
  height: (12 / 10).h,
  color: craveTheme(context).textColor!,
  fontWeight: FontWeight.w700,
  fontFamily: "Inter");




}