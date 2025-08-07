
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditProfileToggleField extends StatefulWidget {
  final String fieldTitle;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const EditProfileToggleField({
    Key? key,
    required this.fieldTitle,
    this.initialValue = false,
    this.onChanged,
  }) : super(key: key);

  @override
  State<EditProfileToggleField> createState() => _EditProfileToggleFieldState();
}

class _EditProfileToggleFieldState extends State<EditProfileToggleField> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  void _toggleSwitch(bool newValue) {
    setState(() {
      _value = newValue;
    });

    // Notify parent if callback is provided
    if (widget.onChanged != null) {
      widget.onChanged!(newValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 52.h,
      decoration: BoxDecoration(
        border: Border.all(color: const Color.fromRGBO(211, 47, 47, 1)),
        color: Colors.white,
        borderRadius: BorderRadius.circular(10.r),
      ),
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 24.w, 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.fieldTitle,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 16.sp,
              color: Colors.black,
            ),
          ),
          Transform.scale(
            scale: 0.5,
            child: Switch(
              value: _value,
              onChanged: _toggleSwitch,
              activeColor: const Color.fromRGBO(211, 47, 47, 1),
            ),
          ),
        ],
      ),
    );
  }
}