import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class ProfileCarouselSlider extends StatefulWidget {
  double? borderRadius;
  BoxFit? boxFit;
  bool? infiniteScroll;
  double? carouselHeight;
  double? imgWidth;
  RxList<String> imageUrls;

  ProfileCarouselSlider({this.borderRadius, this.boxFit,
    this.imgWidth,
    this.infiniteScroll,
    this.carouselHeight,
    required this.imageUrls});


  @override
  _ProfileCarouselSliderState createState() => _ProfileCarouselSliderState();
}

class _ProfileCarouselSliderState extends State<ProfileCarouselSlider> {
  int _currentPage = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The carousel itself using a PageView
        Container(

          height: widget.carouselHeight, // Adjust as needed (or use ScreenUtil for .h if applicable)
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.imageUrls.length,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return
                ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius ?? 16),
                  child: Image.asset(
                    widget.imageUrls[index],
                    fit: widget.boxFit ?? BoxFit.cover,
                    width: widget.imgWidth ?? double.infinity,
                  ),
                );

              /*Image.network(
                widget.imageUrls[index],
                fit: BoxFit.cover,
                width: double.infinity,
              );
              */
            },
          ),
        ),
        Positioned(
          bottom: 19,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(widget.imageUrls.length, (index) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == index ? 12 : 8,
                height: _currentPage == index ? 12 : 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPage == index ? CraveColors.dark_red : Colors.white,
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
