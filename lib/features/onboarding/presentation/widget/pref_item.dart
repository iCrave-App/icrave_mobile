import 'package:flutter/material.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

class PrefItem<T> extends StatelessWidget {
  String name;
  bool isSelected;
  T value;
  Function(T) onSelect;

  PrefItem(
      {super.key,
      required this.value,
      required this.name,
      required this.isSelected,
      required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onSelect(value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
        decoration: BoxDecoration(
          color: isSelected ? CraveColors.red : Colors.transparent,
          border: Border.all(
            color: Colors.red, // Border color
            width: 1.0,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(10))
        ),
        child: Text(
          name,
          softWrap: true,
          style: CraveTextStyles.caption1(context)
              .copyWith(
          fontWeight: FontWeight.w400,
              color: isSelected ? Colors.white : CraveColors.black
          ),
        ),
      ),
    );
  }
}
