import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/theme/theme_extensions.dart';

class CraveTextField extends StatefulWidget {
  final String? hintText;
  final TextStyle? textStyle;
  final InputDecoration? inputDecoration;
  final void Function(String)? onChanged;
  final void Function()? onEditingComplete;
  final TextInputType? keyboardType;
  final bool obscureText;
  final String? errorMessage;
  final FocusNode? focusNode;
  final String? labelText;
  final String? prefixText;
  final TextEditingController? controller;
  final bool enabled;
  final List<TextInputFormatter>? inputFormatters;
  final bool enableInteractiveSelection;
  final double borderRadius;
  final double? hintSize;
  final Color? fillColor;
  final List<Widget>? suffixIcons;
  final Widget? prefixIcon;
  final String? helperText;
  final bool isTransparentBorder;
  final Color? labelColor;
  final Color? hintColor;
  final Color? errorColor;
  final int? maxLines;
  final TextInputAction? action;
  final TextCapitalization textCapitalization;
  final Color? borderColor;
  final BoxConstraints? prefixIconConstraints;
  final int maxLength;
  final EdgeInsetsGeometry? contentPadding;
  final IconData? topIcon;
  final String? topName;
  final bool? hasButton;
  final bool? hasSuccess;
  final bool? isLoading;
  final String? successMessage;
  final AutovalidateMode? autoValidateMode;
  final int? minLines;
  final Function(String?)? savedValuefx;
  final String? Function(String?)? validatorfx;

  const CraveTextField({
    super.key,
    this.hintText,
    this.suffixIcons,
    this.prefixIcon,
    this.onChanged,
    this.onEditingComplete,
    this.keyboardType,
    this.errorMessage,
    this.controller,
    this.focusNode,
    this.isLoading = false,
    this.prefixText,
    this.borderRadius = 5.0,
    this.enabled = true,
    this.inputFormatters,
    this.hasSuccess = false,
    this.successMessage,
    this.maxLines,
    this.helperText,
    this.hintSize,
    this.action = TextInputAction.done,
    this.enableInteractiveSelection = true,
    this.obscureText = false,
    this.fillColor,
    this.isTransparentBorder = false,
    this.textCapitalization = TextCapitalization.none,
    this.borderColor,
    this.hintColor= CraveColors.text_field_bg_grey,
    this.labelColor,
    this.labelText,
    this.topIcon,
    this.hasButton = false,
    this.topName,
    this.errorColor,
    this.maxLength = TextField.noMaxLength,
    this.textStyle,
    this.inputDecoration,
    this.prefixIconConstraints,
    this.contentPadding,
    this.autoValidateMode,
    this.minLines,
    this.savedValuefx,
    this.validatorfx,
  });

  @override
  State<CraveTextField> createState() => _CraveTextFieldState();
}

class _CraveTextFieldState extends State<CraveTextField> {
  final internalFocus = FocusNode();

  Widget? label;
  Widget? focusedLabel;
  Widget? unfocusedLabel;
  Color? labelTextColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.h,
      child: TextFormField(
        inputFormatters: widget.inputFormatters,
        autovalidateMode: widget.autoValidateMode,
        autocorrect: false,
        enableSuggestions: false,
        enableInteractiveSelection: widget.enableInteractiveSelection,
        enabled: widget.enabled,
        textCapitalization: widget.textCapitalization,
        controller: widget.controller,
        focusNode: widget.focusNode ?? internalFocus,
        obscureText: widget.obscureText,
        maxLines: widget.maxLines ?? 1,
        minLines: widget.minLines,
        keyboardType: widget.keyboardType,
        maxLength: widget.maxLength,
        textInputAction: widget.action ?? TextInputAction.done,
        onEditingComplete: widget.onEditingComplete,
        onSaved: widget.savedValuefx,
        validator: widget.validatorfx,
        style: widget.textStyle ??
            CraveTextStyles.body2(context).copyWith(
                color: widget.labelColor ?? craveTheme(context).textColor,
                decoration: TextDecoration.none),
        decoration: widget.inputDecoration ??
            InputDecoration(
              counterText: "",
              prefixIconConstraints: widget.prefixIconConstraints,
              helperText: widget.helperText,
              helperStyle: CraveTextStyles.caption1(context).copyWith(
                fontWeight: FontWeight.bold,

              ),
              labelText: widget.labelText,
              errorText:
              widget.errorMessage != null && widget.errorMessage!.isEmpty
                  ? null
                  : widget.errorMessage,

              errorStyle: CraveTextStyles.body2(context).copyWith(
                  fontSize: 8,
                  color: Colors.red,
                  fontWeight: FontWeight.w400),
              contentPadding: widget.contentPadding,
              hintStyle: CraveTextStyles.body2(context).copyWith(
                  fontSize: 14,
                  color: widget.hintColor ?? CraveColors.text_field_bg_grey,
                  fontWeight: FontWeight.w400),
              labelStyle: CraveTextStyles.caption1(context).copyWith(
                  color: widget.labelColor ?? craveTheme(context).textColor,
                  fontWeight: FontWeight.w400),

              enabledBorder: OutlineInputBorder(

                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  borderSide: BorderSide(
                      color: widget.borderColor ?? Colors.transparent,
                      width: 1)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  borderSide: BorderSide(
                      color: widget.borderColor ?? CraveColors.text_field_grey,
                      width: 1)),
              disabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: widget.borderColor ?? CraveColors.text_field_bg_grey,
                      width: 1),
                  borderRadius: BorderRadius.circular(widget.borderRadius)),
              errorBorder: OutlineInputBorder(
                  borderSide: BorderSide(
                      color: widget.errorColor ?? CraveColors.red, width: 1),
                  borderRadius: BorderRadius.circular(widget.borderRadius)),
              focusedErrorBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  borderSide: BorderSide(
                      color: widget.errorColor ?? CraveColors.red, width: 1)),
              filled: true,
              fillColor: widget.fillColor ??  CraveColors.cont_bg_grey,
              hintText: widget.hintText,
              suffixIcon: widget.hasButton!
                  ? widget.suffixIcons != null && widget.suffixIcons!.isNotEmpty
                  ? Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: widget.suffixIcons!
                    .map((e) => e)
                    .toList(),
              )
                  : null
                  : null,
              prefixIcon: widget.prefixIcon,
              prefixText: widget.prefixText != null && widget.prefixText!.isNotEmpty
                  ? "${widget.prefixText!} "
                  : widget.prefixText,
              prefixStyle: widget.textStyle ?? CraveTextStyles.body2(context),
            ),
        onChanged: widget.onChanged,

      ),
    );
  }
}
