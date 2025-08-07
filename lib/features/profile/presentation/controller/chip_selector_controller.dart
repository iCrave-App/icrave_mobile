import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/features/profile/presentation/controller/edit_profile_controller.dart';

class ChipSelectionController extends GetxController {

//question or preference screen calling
var preference = true.obs;
 
 var selectedAnswer = "".obs;

  // Holds a set of selected chips
 RxList<String> selectedChips = <String>[].obs;



final ctrl = Get.find<EditProfileController>();





void selectAnswer(String answer){
  selectedAnswer.value = answer;
  
}

  @override
  void onInit() {
    super.onInit();
    // selectedChips.value = ctrl.selectedLabels;
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    // print("interesttttttt vallllll ${selectedChips.value.length}");
    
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
 // selectedChips.refresh();
}

  bool isSelected(String chip) {
    return selectedChips.contains(chip) || selectedAnswer.value == chip;
  }
}


class idLabel {
  final String id;
  final String label;

  idLabel({required this.id, required this.label});
}

