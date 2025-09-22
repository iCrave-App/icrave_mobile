import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  State<ProfileCarouselSlider> createState() => _ProfileCarouselSliderState();
}

class _ProfileCarouselSliderState extends State<ProfileCarouselSlider> {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(10.0))),
      child: CarouselSlider(
        options: CarouselOptions(
          height: widget.carouselHeight ?? double.infinity,
          enlargeCenterPage: true,
          enableInfiniteScroll: widget.infiniteScroll ?? true,
          viewportFraction: 0.9,
          autoPlay: false,
          aspectRatio: 1.0,
        ),
        items: widget.imageUrls.map((url) {
          return Builder(
            builder: (BuildContext context) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(widget.borderRadius ?? 16),
                child: Image.asset(
                  url,
                  fit: widget.boxFit ?? BoxFit.cover,
                  width: widget.imgWidth ?? double.infinity,
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}
