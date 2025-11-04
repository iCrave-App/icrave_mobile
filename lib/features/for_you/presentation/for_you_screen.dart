import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/data/liked_user.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/for_you_profile_screen.dart';
import 'package:icrave_mobile/features/blind_date/presentation/screens/blind_date_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/render_crave_chips.dart';

class ForYouScreen extends StatefulWidget {
  ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> with TickerProviderStateMixin {
  ForYouController forYouCtrl = Get.find<ForYouController>();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<String> choices = [
    "Recommended",
    "New Comers",
    "Nearby",
    "Recently Active",
  ];

  // final profiles = [
  //   ProfileData(
  //     name: 'Charlie',
  //     age: 20,
  //     distance: '30km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9', // Replace with your image
  //     isSelected: true, // The first card is selected
  //   ),
  //   ProfileData(
  //     name: 'Paul',
  //     age: 30,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Marian',
  //     age: 19,
  //     distance: '100km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Bimbo',
  //     age: 20,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Paul',
  //     age: 30,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Marian',
  //     age: 19,
  //     distance: '100km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Bimbo',
  //     age: 20,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Paul',
  //     age: 30,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Marian',
  //     age: 19,
  //     distance: '100km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  //   ProfileData(
  //     name: 'Bimbo',
  //     age: 20,
  //     distance: '20km Away',
  //     imageUrl:
  //     'https://images.unsplash.com/photo-1517841905240-472988babdf9',
  //   ),
  // ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CraveRoundedAppBar(
        "For You",
        subText: "Immerse yourself in new experiences and discoveries.",
      ),
      body: Column(
        children: [
          // Blind Date Card at the top
          _buildBlindDateCard(),
          
          // Tab Bar
          Container(
            margin: EdgeInsets.symmetric(horizontal: 18.w),
            child: TabBar(
              controller: _tabController,
              labelColor: CraveColors.red,
              unselectedLabelColor: Colors.grey,
              indicatorColor: CraveColors.dark_red,
              tabs: const [
                Tab(text: "Recommended"),
                Tab(text: "Liked You"),
                Tab(text: "You Liked"),
              ],
            ),
          ),
          
          // Tab Content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildRecommendedTab(),
                _buildLikedYouTab(),
                _buildYouLikedTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBlindDateCard() {
    return Container(
      margin: EdgeInsets.all(18.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [CraveColors.dark_red, CraveColors.dark_red.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Blind Date",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  "Find your perfect match without seeing them first",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => BlindDateScreen()),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: CraveColors.dark_red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.r),
              ),
            ),
            child: Text("Join"),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedTab() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Column(
        children: [
          SizedBox(height: 10.h),
          RenderCraveChips(itemList: choices),
          SizedBox(height: 10.h),
          Expanded(child: displayProfiles(forYouCtrl.filteredMatches)),
        ],
      ),
    );
  }

  Widget _buildLikedYouTab() {
    return Obx(() => Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: forYouCtrl.isLoadingLikedMe.value
          ? const Center(child: CircularProgressIndicator())
          : displayLikedYouProfiles(forYouCtrl.usersWhoLikedMe),
    ));
  }

  Widget _buildYouLikedTab() {
    return Obx(() => Container(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: forYouCtrl.isLoadingYouLiked.value
          ? const Center(child: CircularProgressIndicator())
          : displayYouLikedProfiles(forYouCtrl.usersYouLiked),
    ));
  }
}

Widget displayProfiles(RxList<ForYouPotentialMatch> matches) {
  return Obx(() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8.0),
        child: GridView.builder(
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
      ));
}

Widget displayLikedYouProfiles(RxList<LikedUser> users) {
  return Obx(() => users.isEmpty
      ? const Center(
          child: Text(
            "No one has liked you yet",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        )
      : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: GridView.builder(
            itemCount: users.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
            ),
            itemBuilder: (context, index) {
              return LikedUserCard(
                user: users[index],
                isBlurred: true, // Mask profiles for premium feature
              );
            },
          ),
        ));
}

Widget displayYouLikedProfiles(RxList<LikedUser> users) {
  return Obx(() => users.isEmpty
      ? const Center(
          child: Text(
            "You haven't liked anyone yet",
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),
        )
      : Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: GridView.builder(
            itemCount: users.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12.0,
              crossAxisSpacing: 12.0,
            ),
            itemBuilder: (context, index) {
              return LikedUserCard(
                user: users[index],
                isBlurred: false,
              );
            },
          ),
        ));
}

class ProfileCard extends StatelessWidget {
  final ForYouPotentialMatch forYouPotentialMatch;

  const ProfileCard({Key? key, required this.forYouPotentialMatch})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matchUserData = forYouPotentialMatch.profile;
    return Stack(
      children: [
        // Image Section
        ClipRRect(
          borderRadius: const BorderRadius.vertical(
              top: Radius.circular(16.0), bottom: Radius.circular(16.0)),
          child: Image.network(
            matchUserData.pictures.first.url,
            fit: BoxFit.cover,
            width: double.infinity,
            height: 200, // You can adjust the height as per your needs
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

class LikedUserCard extends StatelessWidget {
  final LikedUser user;
  final bool isBlurred;

  const LikedUserCard({
    Key? key,
    required this.user,
    required this.isBlurred,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profile = user.profile;
    final pictures = profile.pictures;
    final imageUrl = pictures.isNotEmpty ? pictures.first.url : '';

    return Stack(
      children: [
        // Image Section
        ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          child: imageUrl.isNotEmpty
              ? Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 200,
                )
              : Container(
                  width: double.infinity,
                  height: 200,
                  color: Colors.grey[300],
                  child: const Icon(Icons.person, size: 50, color: Colors.grey),
                ),
        ),
        
        // Blur overlay for "Liked You" profiles
        if (isBlurred)
          ClipRRect(
            borderRadius: BorderRadius.circular(16.0),
            child: Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.3),
              ),
              child: const Center(
                child: Icon(
                  Icons.lock,
                  color: Colors.white,
                  size: 30,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name & Age
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        isBlurred 
                            ? "Someone likes you!" 
                            : '${profile.firstName}, ${profile.age}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (user.isMatch)
                      const Icon(
                        Icons.favorite,
                        color: Colors.red,
                        size: 18,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                // Distance or interaction type
                Row(
                  children: [
                    Icon(
                      user.interactionType == 'superlike' 
                          ? Icons.star 
                          : Icons.favorite_border,
                      color: user.interactionType == 'superlike' 
                          ? Colors.amber 
                          : Colors.red,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      user.interactionType == 'superlike' 
                          ? 'Super Liked' 
                          : 'Liked',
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
