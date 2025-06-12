import 'package:get/get.dart';

class ChipSelectionController extends GetxController {
  // Holds a set of selected chips
  var selectedChips = <String>{}.obs;

  void toggleChip(String chip) {
    if (selectedChips.contains(chip)) {
      selectedChips.remove(chip);
    } else {
      selectedChips.add(chip);
    }
  }

  bool isSelected(String chip) {
    return selectedChips.contains(chip);
  }
}
