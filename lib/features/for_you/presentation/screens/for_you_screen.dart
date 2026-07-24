import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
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
    // Fetch matches when screen is first created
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
                mainAxisAlignment: MainAxisAlignment.center,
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
              );
            }),
            SizedBox(height: 10.h),
            Expanded(
              child: Obx(() {
                if (forYouCtrl.isLoadingMatches.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: CraveColors.dark_red, // iCrave's red color
                      strokeWidth: 3,
                    ),
                  );
                }

                if (!forYouCtrl.isValidresponse.value) {
                  return SingleChildScrollView(
                    physics: AlwaysScrollableScrollPhysics(),
                    child: Container(
                      height: MediaQuery.of(context).size.height * 0.6,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              "Failed to load matches",
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _refreshMatches,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: CraveColors.red,
                              ),
                              child: Text("Retry"),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: _refreshMatches,
                  color: CraveColors.dark_red, // Red refresh indicator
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
      physics: AlwaysScrollableScrollPhysics(),
      children: [
        Container(
          height: 400,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.person_search,
                  size: 60,
                  color: Colors.grey,
                ),
                SizedBox(height: 16),
                Text(
                  "No matches available",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[700],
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
      physics: AlwaysScrollableScrollPhysics(),
      itemCount: matches.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12.0,
        crossAxisSpacing: 12.0,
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
        height: 200,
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
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16.0), bottom: Radius.circular(16.0)),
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
              child: Center(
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
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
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
                        '${matchUserData.firstName}, ${matchUserData.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (matchUserData.isVerified)
                      const Icon(
                        Icons.verified,
                        color: Colors.blue,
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
                      forYouPotentialMatch.distance.toString(),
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
}

class ProfileData {
  final String name;
  final int age;
  final String distance;
  final String imageUrl;
  final bool isSelected;

  ProfileData({
    required this.name,
    required this.age,
    required this.distance,
    required this.imageUrl,
    this.isSelected = false,
  });
}
