import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/data/date_details.dart';
import 'package:icrave_mobile/features/onboarding/presentation/widget/onboarding_app_bar.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:shimmer/shimmer.dart';

import '../../../../utils/constants/crave_colors.dart';
import '../../../../utils/constants/crave_constants.dart';
import '../../../../utils/constants/crave_text_styles.dart';
import '../../../dashboard/presentation/screens/dashboard.dart';
import '../../../for_you/presentation/screens/for_you_screen.dart';
import '../controllers/blind_date_controller.dart';
import 'meet_match.dart';

class MatchesScreen extends StatefulWidget {
  static const String path = "/matchescreen";
  const MatchesScreen({super.key});

  @override
  State<MatchesScreen> createState() => _MatchesScreenState();
}

class _MatchesScreenState extends State<MatchesScreen> {
  final BlindDateController blindDateCtrl = Get.find<BlindDateController>();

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
    final profiles = blindDateCtrl.blindDateDetails.value?.result?.matches;
    if (profiles == null || profiles.isEmpty) {
      return Center(
        child: Container(
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: CraveColors.red),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Text(
                "No matches found",
                style: CraveTextStyles.caption1(context).copyWith(
                    fontWeight: FontWeight.w500, color: CraveColors.white),
              ),
            )),
      );
    }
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
          final match = profiles[index];
          final isRevealed = revealedIndices.contains(index);
          // isRevealed ? match.profile.copyWith(viewed: true) : false;
          return GestureDetector(
            onTap: () async {
              final matchUserId = match.id;
              if (isRevealed) {
                await blindDateCtrl.selectDateMatch(matchUserId, match);
              } else {
                bool success =
                    await blindDateCtrl.viewBlindDateMatch(matchUserId);
                if (success) {
                  setState(() {
                    revealedIndices.add(index);
                  });
                }
              }
            },
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: isRevealed
                  ? MatchesProfileCard(profile: match)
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

class MatchesProfileCard extends StatelessWidget {
  final Matche profile;
  const MatchesProfileCard({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    final user = profile.profile;
    if (user == null) {
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Center(
          child: Text("Invalid profile"),
        ),
      );
    }
    String imageUrl = user.pictures.isNotEmpty ? user.pictures[0].url : "";
    return Stack(
      children: [
        // Image Section
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16.0), bottom: Radius.circular(16.0)),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200,
            errorWidget: (context, url, error) {
              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                ),
              );
            },
            placeholder: (context, url) {
              return Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                  ),
                ),
              );
            },
            // You can adjust the height as per your needs
          ),
        ),
        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            borderRadius:
                BorderRadius.circular(16.0), // Same radius as the image
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                CraveColors.black.withOpacity(0.7),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Card Content Section
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(12.0),
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16.0),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Verified icon
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${user.firstName}, ${user.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.verified,
                      color: Colors.amber,
                      size: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // Location row
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${user.distance}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget shimmerWidget({double width = 200, double height = 16}) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
      ),
    );
  }
}
