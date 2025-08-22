import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/controllers/for_you_controller.dart';
import 'package:icrave_mobile/features/for_you/presentation/screens/for_you_profile_screen.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/widgets/crave_rounded_app_bar.dart';
import 'package:icrave_mobile/utils/widgets/render_crave_chips.dart';

class ForYouScreen extends StatefulWidget {
  ForYouScreen({super.key});

  @override
  State<ForYouScreen> createState() => _ForYouScreenState();
}

class _ForYouScreenState extends State<ForYouScreen> {
  ForYouController forYouCtrl = Get.find<ForYouController>();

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
    //var matches = forYouCtrl.forYouPotentialMatches.value;

    return Scaffold(
      appBar: CraveRoundedAppBar(
        "For You",
        subText: "Immerse yourself in new experiences and discoveries.",
      ),
      body: Container(
        padding: const EdgeInsets.all(18.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 10.h,
            ),
            RenderCraveChips(itemList: choices),
            SizedBox(
              height: 10.h,
            ),
            Expanded(child: displayProfiles(forYouCtrl.filteredMatches)),
          ],
        ),
      ),
    );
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
