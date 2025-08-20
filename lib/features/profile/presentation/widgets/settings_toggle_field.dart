import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SettingsToggleField extends StatefulWidget {
  final String fieldTitle;
  final bool initialValue;
  final ValueChanged<bool>? onChanged;

  const SettingsToggleField({
    Key? key,
    required this.fieldTitle,
    this.initialValue = false,
    this.onChanged,
  }) : super(key: key);

  @override
  _SettingsToggleFieldState createState() => _SettingsToggleFieldState();
}

class _SettingsToggleFieldState extends State<SettingsToggleField> {
  late bool _value;

  @override
  void initState() {
    super.initState();
    _value = widget.initialValue;
  }

  void _toggleSwitch(bool val) {
    setState(() {
      _value = val;
    });
    if (widget.onChanged != null) {
      widget.onChanged!(val);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 16.h, 24.w, 16.h),
      margin: EdgeInsets.only(bottom: 12.h),
      decoration: BoxDecoration(
        color: const Color.fromRGBO(243, 243, 243, 1),
        borderRadius: BorderRadius.circular(4.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.fieldTitle,
            style: TextStyle(
              fontWeight: FontWeight.w400,
              fontSize: 14.sp,
              color: const Color.fromRGBO(22, 22, 22, 0.87),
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

