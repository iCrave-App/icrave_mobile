import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/adjust_preference_screen.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/for_you_profile_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/services/navigation_service.dart';
import 'package:icrave_mobile/utils/services/subscription_access_service.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/crave_chips.dart';
import 'package:icrave_mobile/utils/widgets/white_button.dart';

class ForYouScreen extends StatefulWidget {
  ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
  ForYouController forYouCtrl = Get.find<ForYouController>();
  final SubscriptionAccessService subscriptionAccessCtrl =
      Get.find<SubscriptionAccessService>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      forYouCtrl.loadMatches();
    });
  }

  Future<void> _refreshMatches() async {
    forYouCtrl.resetMatches();
    await forYouCtrl.loadMatches();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveRoundedAppBar(
        headerText: "For You",
        subText: "Immerse yourself in new experiences and discoveries.",
        appBarWidget: Obx(
          () => subscriptionAccessCtrl.hasPaidAccess.value
              ? SizedBox(
                  width: 125.w,
                  height: 30.h,
                  child: CraveWhiteButton(
                      onPressed: () {
                        NavigationService().push(page: BlindDateScreen.path);
                      },
                      text: "Blind Date"),
                )
              : const SizedBox.shrink(),
        ),
      ),
      body: Container(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10.h),
            Obx(() {
              final choices = subscriptionAccessCtrl.hasPaidAccess.value
                  ? const ["Likes", "Likes You"]
                  : const ["Likes"];

              if (!choices.contains(forYouCtrl.selectedItem.value)) {
                forYouCtrl.selectedItem.value = "Likes";
              }

              return Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: choices
                        .map((choice) => Obx(() => CraveChips(
                              item: choice,
                              isSelected: forYouCtrl.selectedItem.value == choice,
                              onTap: () {
                                if (forYouCtrl.selectedItem.value == choice) {
                                  forYouCtrl.resetMatches();
                                } else {
                                  forYouCtrl.selectedItem.value = choice;
                                  forYouCtrl.filterMatches(choice);
                                }
                              },
                            )))
                        .toList(),
                  ),
                  InkWell(
                    onTap: () {
                      Get.to(() => const AdjustPreferenceScreen());
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: CraveColors.red.withOpacity(0.5)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.tune, color: CraveColors.red, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            "Filter",
                            style: TextStyle(
                              color: CraveColors.red,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }),
            SizedBox(height: 10.h),
            Expanded(
              child: Obx(() {
                if (forYouCtrl.isLoadingMatches.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: CraveColors.dark_red,
                      strokeWidth: 3,
                    ),
                  );
                }

                if (!forYouCtrl.isValidresponse.value) {
                  return SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.grey,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Failed to load matches",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refreshMatches,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CraveColors.red,
                              ),
                              child: const Text("Retry"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshMatches,
                  color: CraveColors.dark_red,
                  child: displayProfiles(forYouCtrl.filteredMatches),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

Widget displayProfiles(RxList<ForYouPotentialMatch> matches) {
  if (matches.isEmpty) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.person_search,
                  size: 64,
                  color: CraveColors.red,
                ),
                const SizedBox(height: 16),
                Text(
                  "No Matches in Your Radius",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Text(
                    "Try expanding your distance or age preferences to discover people nearby.",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton.icon(
                  onPressed: () {
                    Get.to(() => const AdjustPreferenceScreen());
                  },
                  icon: const Icon(Icons.tune, color: Colors.white, size: 18),
                  label: const Text("Expand Preferences", style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: CraveColors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8.0),
    child: GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: matches.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.0,
        crossAxisSpacing: 12.0,
        childAspectRatio: 0.72,
      ),
      itemBuilder: (context, index) {
        return InkWell(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => ForYouProfileScreen(
                          forYouPotentialMatch: matches[index])));
            },
            child: ProfileCard(forYouPotentialMatch: matches[index]));
      },
    ),
  );
}

class ProfileCard extends StatelessWidget {
  final ForYouPotentialMatch forYouPotentialMatch;

  const ProfileCard({Key? key, required this.forYouPotentialMatch})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matchUserData = forYouPotentialMatch.profile;
    final forYouCtrl = Get.find<ForYouController>();
    final subscriptionAccessCtrl = Get.find<SubscriptionAccessService>();

    final bool isLikesYou = forYouCtrl.selectedItem.value == "Likes You";
    final bool isPaidUser = subscriptionAccessCtrl.canSeeLikes;
    final bool shouldMask = isLikesYou && !isPaidUser;

    final imageUrl = matchUserData.pictures.isNotEmpty
        ? (matchUserData.pictures.first.url ?? '')
        : '';

    Widget imageWidget() {
      if (imageUrl.isEmpty) {
        return Container(
          color: Colors.black12,
          alignment: Alignment.center,
          child: const Icon(
            Icons.person,
            color: Colors.white54,
            size: 48,
          ),
        );
      }
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => Container(
          color: Colors.black12,
          alignment: Alignment.center,
          child: const Icon(
            Icons.person,
            color: Colors.white54,
            size: 48,
          ),
        ),
      );
    }

    return Stack(
      children: [
        // Image Section
        ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          child: imageWidget(),
        ),
        // Mask overlay for non-paid users
        if (shouldMask)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.0),
                color: Colors.black.withOpacity(0.8),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.lock, color: Colors.white, size: 40),
                    SizedBox(height: 8),
                    Text(
                      "Upgrade to Premium",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        // Gradient Overlay
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.0),
            gradient: LinearGradient(
              colors: [
                Colors.transparent,
                CraveColors.black.withOpacity(0.8),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
        // Quick Action Buttons Top-Right
        if (!shouldMask)
          Positioned(
            top: 8,
            right: 8,
            child: Row(
              children: [
                GestureDetector(
                  onTap: () async {
                    await forYouCtrl.passUser(matchUserData.id);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, color: Colors.white, size: 16),
                  ),
                ),
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: () async {
                    await forYouCtrl.likeUser(matchUserData.id);
                    Get.snackbar(
                      "Liked!",
                      "Liked ${matchUserData.firstName}",
                      snackPosition: SnackPosition.BOTTOM,
                      backgroundColor: CraveColors.red,
                      colorText: Colors.white,
                      duration: const Duration(seconds: 2),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: const BoxDecoration(
                      color: CraveColors.red,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.favorite, color: Colors.white, size: 16),
                  ),
                ),
              ],
            ),
          ),
        // Card Content Section
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${matchUserData.firstName}, ${matchUserData.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (matchUserData.isVerified)
                      const Icon(
                        Icons.verified,
                        color: Colors.blue,
                        size: 16,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "${forYouPotentialMatch.distance} km away",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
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
}
