// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';

// Widget settingsToggleField({
//   required String fieldTitle,
//   required bool value,
//   //required Function(bool) onChanged,
// }) {
//   return Container(
//     decoration: BoxDecoration(
//         color: const Color.fromRGBO(243, 243, 243, 1),
//         borderRadius: BorderRadius.circular(4.r)),
//     margin: EdgeInsets.only(bottom: 12.h),
//     padding: EdgeInsets.fromLTRB(12.w, 16.h, 24.w, 16.h),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(
//           fieldTitle,
//           style: TextStyle(
//             fontWeight: FontWeight.w400,
//             fontSize: 14.sp,
//             color: const Color.fromRGBO(22, 22, 22, 0.87),
//           ),
//         ),
//         Transform.scale(
//           scale: 0.5,
//           child: Switch(
//             value: value,
//             onChanged: (val) {},
//             activeColor: const Color.fromRGBO(211, 47, 47, 1),
//           ),
//         ),
//       ],
//     ),
//   );
// }
