import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/theme/theme_extensions.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class CraveDropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final String? labelText;
  final String? errorText;
  final String? helperText;
  final double borderRadius;
  final Color? borderColor;
  final Color? fillColor;
  final Color? labelColor;
  final Color? errorColor;
  final EdgeInsetsGeometry? contentPadding;
  final List<Widget>? suffixIcons;
  final Widget? prefixIcon;
  final String? hintText;
  final TextStyle? hintStyle;
  final TextStyle? labelStyle;
  final TextStyle? errorStyle;
  final TextStyle? helperStyle;
  final bool isExpanded;
  final Widget? icon;
  final Color? dropdownColor;
  final double menuHeight;
  final double? itemHeight;
  final Widget Function(T)? itemBuilder;

  const CraveDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.labelText,
    this.errorText,
    this.helperText,
    this.borderRadius = 8.0,
    this.borderColor,
    this.fillColor,
    this.labelColor,
    this.errorColor,
    this.contentPadding,
    this.suffixIcons,
    this.prefixIcon,
    this.hintText,
    this.hintStyle,
    this.labelStyle,
    this.errorStyle,
    this.helperStyle,
    this.isExpanded = true,
    this.icon,
    this.dropdownColor,
    this.menuHeight = 200.0,
    this.itemHeight = 56.0,
    this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: _buildInputDecoration(context),
      items: items,
      onChanged: onChanged,
      isExpanded: isExpanded,
      icon: icon ??  PhosphorIcon(PhosphorIcons.caretDown(PhosphorIconsStyle.light), color: CraveColors.dark_red,),
      dropdownColor: dropdownColor ?? CraveColors.cont_bg_grey,
      menuMaxHeight: menuHeight,
      itemHeight: itemHeight,
      borderRadius: BorderRadius.circular(borderRadius),
      selectedItemBuilder: itemBuilder != null
          ? (context) => items.map((item) => itemBuilder!(item.value!)).toList()
          : null,
    );
  }
  InputDecoration _buildInputDecoration(BuildContext context) {
    return InputDecoration(
     // labelText: labelText,
      errorText: errorText,
      helperText: helperText,
      helperStyle: helperStyle ?? CraveTextStyles.caption1(context).copyWith(

        fontWeight: FontWeight.bold,
      ),
      errorStyle: errorStyle ?? CraveTextStyles.body2(context).copyWith(
        fontSize: 8,
      //  color: errorColor ?? Colors.red,
        fontWeight: FontWeight.w400,
      ),
      contentPadding: contentPadding ?? const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      labelStyle: labelStyle ??
          CraveTextStyles.caption1(context).copyWith(
        color: labelColor ?? craveTheme(context).textColor,
        fontWeight: FontWeight.w400,
      ),
      hintText: hintText,
      hintStyle:
      hintStyle ?? CraveTextStyles.body2(context).copyWith(
        fontSize: 14,
        color:  CraveColors.text_field_bg_grey,
        fontWeight: FontWeight.w400,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: borderColor ?? Colors.transparent,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: borderColor ?? Colors.transparent,
          width: 1,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
         color: errorColor ?? CraveColors.red,
          width: 1,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        borderSide: BorderSide(
          color: errorColor ?? CraveColors.red,
          width: 1,
        ),
      ),
      filled: true,
      fillColor: fillColor ??
          CraveColors.cont_bg_grey,
      suffixIcon: suffixIcons != null
          ? Row(
        mainAxisSize: MainAxisSize.min,
        children: suffixIcons!,
      )
          : null,
      prefixIcon: prefixIcon,
    );
  }
}