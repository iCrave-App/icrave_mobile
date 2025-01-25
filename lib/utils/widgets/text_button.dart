import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class CraveTextButton extends StatelessWidget {

  VoidCallback onPressed;

  String text;


  CraveTextButton({required this.onPressed, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      child: TextButton(
        style: TextButton.styleFrom(
          backgroundColor: Colors.transparent, // Make the button transparent
          shadowColor: Colors.transparent, // Remove shadow
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: CraveColors.reddish_orange, // Text color white to contrast with gradient
          ),
        ),
      ),
    );
  }
}
