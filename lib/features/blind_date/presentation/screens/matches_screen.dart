import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../../../for_you/presentation/for_you_screen.dart';
import 'meet_match.dart';

class MatchesScreen extends StatefulWidget {
  static const String path = "/matchescreen";
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final profiles = [
    ProfileData(
      name: 'Charlie',
      age: 20,
      distance: '30km Away',
      imageUrl:
          'https://images.unsplash.com/photo-1517841905240-472988babdf9', // Replace with your image
      isSelected: true, // The first card is selected
    ),
    ProfileData(
      name: 'Paul',
      age: 30,
      distance: '20km Away',
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9',
    ),
    ProfileData(
      name: 'Marian',
      age: 19,
      distance: '100km Away',
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9',
    ),
    ProfileData(
      name: 'Bimbo',
      age: 20,
      distance: '20km Away',
      imageUrl: 'https://images.unsplash.com/photo-1517841905240-472988babdf9',
    ),
  ];
  final Set<int> revealedIndices = {};
  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.sizeOf(context);

    return Scaffold(
        body: Container(
      height: size.height,
      width: size.width,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "${CraveConstants.baseImg}/matches_bg1.jpg",
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.9,
            child: Image.asset(
              "${CraveConstants.baseImg}/matches_bg2.png",
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.white.withOpacity(0.9)),
          ),
          SafeArea(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                    child: const Icon(Icons.arrow_back,
                        color: CraveColors.dark_red),
                    onTap: () {
                      // Navigator.pop(context);
                      NavigationService().push(page: DashboardScreen.path);
                    }),
                const SizedBox(height: 20),
                Text(
                  "Your Blind Date Matches",
                  style: CraveTextStyles.headLine1(context).copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
                // SizedBox(height: 5),
                Text(
                  "Choose your ideal partner.",
                  style: CraveTextStyles.headLine1(context).copyWith(
                    fontWeight: FontWeight.w400,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 60),
                Expanded(
                  child: displayMatches(),
                ),
              ],
            ),
          ))
        ],
      ),
    ));
  }

  displayMatches() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0.0),
      child: GridView.builder(
        itemCount: profiles.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2, // 2 columns
          mainAxisSpacing: 12.0,
          crossAxisSpacing: 12.0,
        ),
        itemBuilder: (context, index) {
          final isRevealed = revealedIndices.contains(index);

          return GestureDetector(
            onTap: () {
              if (isRevealed) {
                NavigationService().push(
                  page: MeetMatch.path,
                  arguments: profiles[index],
                );
              } else {
                setState(() {
                  revealedIndices.add(index);
                });
              }
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isRevealed
                  ? ProfileCard(profile: profiles[index])
                  : Container(
                      key: ValueKey('cover_$index'),
                      decoration: BoxDecoration(
                        image: const DecorationImage(
                          image: AssetImage(
                              "${CraveConstants.baseImg}/match_cover.png"),
                          fit: BoxFit.cover,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
