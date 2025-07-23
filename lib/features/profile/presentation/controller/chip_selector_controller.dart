import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChipSelectionController extends GetxController {

//question or preference screen calling
var preference = true.obs;

  // Holds a set of selected chips
var selectedChips = <String>{}.obs;
var selectedAnswer = "".obs;


void selectAnswer(String answer){
  selectedAnswer.value = answer;
  
}




void toggleChip(String chip) {
  if (selectedChips.contains(chip)) {
    selectedChips.remove(chip);
  } else {
    if (selectedChips.length >= 5) {
      Get.snackbar(
        "Limit Reached",
        "You can only select up to 5 interests.",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.withOpacity(0.8),
        colorText: Colors.white,
      );
      return; // exit  so the chip isn't added
    }
    selectedChips.add(chip);
  }

  // Refresh only if the state has changed
  selectedChips.refresh();
}

  bool isSelected(String chip) {
    return selectedChips.contains(chip) || selectedAnswer.value == chip;
  }
}
