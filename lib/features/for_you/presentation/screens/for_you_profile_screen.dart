import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:icrave_mobile/features/dashboard/presentation/widgets/bio_container.dart';
import 'package:icrave_mobile/features/for_you/data/for_you_potential_match.dart';
import 'package:icrave_mobile/features/for_you/presentation/widget/image_carousel.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

class ForYouProfileScreen extends StatelessWidget {
  final ForYouPotentialMatch forYouPotentialMatch;
  const ForYouProfileScreen({super.key, required this.forYouPotentialMatch});

  @override
  Widget build(BuildContext context) {
    final matchProfile = forYouPotentialMatch.profile;

    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 25.h,
              ),
              _forYouAppBar(context, matchProfile.firstName),
              SizedBox(
                height: 46.h,
              ),
              ImageCarousel(
  images: matchProfile.pictures.map((p) => p.url).toList(),
),

              SizedBox(
                height: 15.h,
              ),
              Text.rich(TextSpan(
                  text: "${matchProfile.firstName}, ",
                  style:
                      TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w700),
                  children: [
                    TextSpan(
                        text: matchProfile.age.toString(),
                        style: TextStyle(fontWeight: FontWeight.w400))
                  ])),
              SizedBox(
                height: 12.h,
              ),
              Text(
                matchProfile.bio ?? "",
                style: TextStyle(fontSize: 14.sp, fontWeight: FontWeight.w400),
              ),
              SizedBox(
                height: 12.h,
              ),
              Row(
                children: [
                  BioContainer(
                    text: "${forYouPotentialMatch.distance.toString()} km away",
                    asset: "${CraveConstants.baseSvg}/map.svg",
                    color: Color.fromRGBO(253, 244, 244, 1),
                    opacity: 1,
                    textColor: Color.fromRGBO(211, 47, 47, 1),
                  ),
                  SizedBox(width: 16.w),
                  BioContainer(
                    text: matchProfile.address,
                    asset: "${CraveConstants.baseSvg}/house.svg",
                    color: Color.fromRGBO(253, 244, 244, 1),
                    opacity: 1,
                    textColor: Color.fromRGBO(211, 47, 47, 1),
                  ),
                ],
              ),
                SizedBox(
                height: 47.h,
              ),
             // _decisionButtons()
            ],
          ),
        ),
      ),
    );
  }
}

Widget _forYouAppBar(BuildContext context, String matchName) {
  return Row(
    children: [
      InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: SizedBox(
          height: 40.h,
          width: 40.w,
          child: Icon(
            Icons.arrow_back_outlined,
            size: 24.sp,
            color: Colors.red,
          ),
        ),
      ),
      SizedBox(
        width: 20.w,
      ),
      Text(
        "Meet $matchName",
        style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w600),
      )
    ],
  );
}

Widget _imageContainer(String image) {
  return ClipRRect(
    borderRadius: BorderRadius.circular(10.r),
    child: Image.network(
      image,
      height: 492.h,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Center(
          child: CircularProgressIndicator(
            value: loadingProgress.expectedTotalBytes != null
                ? loadingProgress.cumulativeBytesLoaded /
                    (loadingProgress.expectedTotalBytes ?? 1)
                : null,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: 492.h,
          width: double.infinity,
          color: Colors.grey[300],
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, size: 50),
        );
      },
    ),
  );
}

Widget _decisionButtons() {
  return Column(children: [
    darkRedGradientButton("Let’s see where this could go", (){}),
    SizedBox(height: 8.h),
    InkWell(
      onTap: () {
        
      },
      child: SizedBox(
        height: 40.h ,
        child: Center(
          child: Text(
            "No, not Interested",
            style: TextStyle(
              color: Color.fromRGBO(211, 47, 47, 1),
              fontSize: 16.sp,
              fontWeight: FontWeight.w600
            ),
          ),
        ),
      ),
    ),
    SizedBox(
      height: 48.h,
    )
  ]);
}


  Widget darkRedGradientButton(String text, VoidCallback onTap) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      //width: 96.w,
      height: 40.h, 
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color.fromRGBO(211, 47, 47, 1),
            Color.fromRGBO(138, 0, 0, 1)
          ], // Your gradient colors
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(5.r),
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}
