import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';

class Loader1 extends StatelessWidget {
  double? height;
  double? width;

   Loader1({super.key, this.width, this.height});

  @override
  Widget build(BuildContext context) {
        return SizedBox(
        height: (height ?? 30).h,
        width: (width ?? 30).w,
        child: Image.asset(
          "${CraveConstants.baseGifs}/loading.gif",
        ));
  }

}


class HeartBeatAnimation extends StatefulWidget {
  final List<String> heartVariants = [
    '${CraveConstants.baseImg}/default.png',
    '${CraveConstants.baseImg}/variant2.png',
    '${CraveConstants.baseImg}/variant3.png',
    '${CraveConstants.baseImg}/variant4.png',
  ];

  @override
  _HeartBeatAnimationState createState() => _HeartBeatAnimationState();
}

class _HeartBeatAnimationState extends State<HeartBeatAnimation>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);

    _animation = TweenSequence<double>(
      [
        TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.2), // Beat up
          weight: 25,
        ),
        TweenSequenceItem(
          tween: Tween(begin: 1.2, end: 0.9), // Beat down
          weight: 25,
        ),
        TweenSequenceItem(
          tween: Tween(begin: 0.9, end: 1.1), // Second beat up
          weight: 25,
        ),
        TweenSequenceItem(
          tween: Tween(begin: 1.1, end: 1.0), // Return to normal
          weight: 25,
        ),
      ],
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 1.0, curve: Curves.easeInOut),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        // Cycle through 4 variants based on animation value
        final variantIndex = ((_animation.value * 4) % 4).floor();
        return Transform.scale(
          scale: _animation.value,
          child: Image.asset(
            widget.heartVariants[variantIndex],
            width: 100,
            height: 100,
            fit: BoxFit.contain,
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

