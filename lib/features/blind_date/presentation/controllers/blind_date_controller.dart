import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/matches_screen.dart';

import '../../../../utils/services/local_storage/secure_storage_service.dart';
import '../../../../utils/services/navigation_service.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../screens/blind_date_screen.dart';
import '../screens/blind_date_sent.dart';

class BlindDateController extends GetxController {

  SecureStorageService _secureStorageService = SecureStorageService();
  bool hasCompletedBlindDatesetup = false;

  movetoMatches() {
    NavigationService().push(page: BlindDateSent.path);
    hasCompletedBlindDatesetup = true;
  }

  blindDateNav() {
    if (hasCompletedBlindDatesetup == true) {
      NavigationService().push(page: MatchesScreen.path);
    } else {
      NavigationService().push(page: BlindDateScreen.path);
    }
  }
}
