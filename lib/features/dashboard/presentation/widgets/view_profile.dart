import 'package:flutter/material.dart';
import 'package:icrave_mobile/features/dashboard/data/potential_match.dart';
import 'package:icrave_mobile/features/dashboard/presentation/screens/profile_info.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class ViewProfile extends StatelessWidget {
  final PotentialMatch potentialMatch;

  const ViewProfile(this.potentialMatch, {super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        NavigationService().pushWithAnimUp(page: ProfileInfoScreen(potentialMatch: potentialMatch));
      },
      onVerticalDragEnd: (details){
        if (details.primaryVelocity! < 0) {
          NavigationService().pushWithAnimUp(page: ProfileInfoScreen(potentialMatch: potentialMatch,) );
        }
      },

      child: Container(
        width: 97, // Adjust width as needed
        height: 47, // Should be half of the width for perfect semicircle
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(47), // Radius should match height
            topRight: Radius.circular(47),
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [CraveColors.dark_red, Color(0xFF990000)],
          ),
        ),
        child:  Center(
          child: PhosphorIcon(
            PhosphorIcons.arrowFatLinesUp(PhosphorIconsStyle.light), // Replace with desired icon
            color: Colors.white,
            size: 20, // Adjust icon size as needed
          ),
        ),
      ),
    );
  }
}
