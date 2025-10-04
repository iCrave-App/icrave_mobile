import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class DeleteAccountDialog extends StatelessWidget {
  final VoidCallback? onConfirm;
  final VoidCallback? onCancel;

  const DeleteAccountDialog({
    Key? key,
    this.onConfirm,
    this.onCancel,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        
        borderRadius: BorderRadius.circular(10.r),
      ),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
            child: Column(
              children: [
                // Icon and Header
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      PhosphorIcons.warningOctagon(PhosphorIconsStyle.fill),
                      color: Colors.red,
                      size: 20.sp,
                    ),
                    SizedBox(width: 16.w),
                    Expanded(
                      child: Text(
                        "Are you sure you want to delete your account and lose all chat data?",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14.sp,
                          color: Colors.red.shade700,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 24.h),

                // Description
                Text(
                  "By deleting your account, you'll lose access to all chat history and messages. Purchases are non-refundable.",
                  style: TextStyle(fontSize: 14.sp, color: Colors.black87),
                ),

                SizedBox(height: 48.h),
              ],
            ),
          ),

          // Buttons
          Column(
            children: [
              // No Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: onCancel ?? () => Navigator.of(context).pop(),
                  child: Text(
                    "No",
                    style: TextStyle(
                      color: Color.fromRGBO(211, 47, 47, 1),
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Yes Button
              Container(
                width: double.infinity,
                height: 50.h,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color.fromRGBO(211, 47, 47, 1),
                      Color.fromRGBO(138, 0, 0, 1)
                    ], // Your gradient colors
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(5.r),
                ),
                
                child: ElevatedButton(
                  onPressed: onConfirm ?? () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5.r),
                    ),
                  ),
                  child: const Text(
                    "Yes, please",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
