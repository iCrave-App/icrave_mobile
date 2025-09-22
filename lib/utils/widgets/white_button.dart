import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class CraveWhiteButton extends StatefulWidget {

  VoidCallback onPressed;

  String text;
  String? asset;
  TextStyle? textStyle;



   CraveWhiteButton( {required this.onPressed, required this.text, this.textStyle});


  @override
  State<CraveWhiteButton> createState() => _CraveWhiteButtonState();
}

class _CraveWhiteButtonState extends State<CraveWhiteButton> {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: CraveColors.white
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // Make the button transparent
          shadowColor: Colors.transparent, // Remove shadow
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: widget.onPressed,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              widget.text,
              style: widget.textStyle ?? CraveTextStyles.body2(context).copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: CraveColors.dark_red, // Text color white to contrast with gradient
              ),
            ),
          ],
        ),
      ),
    );
  }
}
