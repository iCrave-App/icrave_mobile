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
  final double? size;
  final Duration? duration;
  
  const HeartBeatAnimation({Key? key, this.size, this.duration}) : super(key: key);

  final List<String> heartVariants = const [
    '${CraveConstants.baseImg}/variant4.png',
    '${CraveConstants.baseImg}/variant3.png', 
    '${CraveConstants.baseImg}/variant2.png',
    '${CraveConstants.baseImg}/default.png',
  ];

  @override
  _HeartBeatAnimationState createState() => _HeartBeatAnimationState();
}

class _HeartBeatAnimationState extends State<HeartBeatAnimation>
    with TickerProviderStateMixin {
  late AnimationController _beatController;
  late AnimationController _ripple1Controller;
  late AnimationController _ripple2Controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _ripple1Animation;
  late Animation<double> _ripple2Animation;
  late Animation<int> _variantAnimation;

  @override
  void initState() {
    super.initState();

    final duration = widget.duration ?? const Duration(milliseconds: 1000);
    
    _beatController = AnimationController(vsync: this, duration: duration)..repeat();
    
    _ripple1Controller = AnimationController(vsync: this, duration: duration)..repeat();
    
    _ripple2Controller = AnimationController(vsync: this, duration: duration)
      ..repeat(period: Duration(milliseconds: (duration.inMilliseconds * 1.5).round()));

    _scaleAnimation = TweenSequence<double>([
      TweenSequenceItem(
        tween: Tween(begin: 1.0, end: 1.12).chain(CurveTween(curve: Curves.easeOutQuart)),
        weight: 12,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.12, end: 0.96).chain(CurveTween(curve: Curves.easeInQuart)),
        weight: 8,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 0.96, end: 1.06).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 8,
      ),
      TweenSequenceItem(
        tween: Tween(begin: 1.06, end: 1.0).chain(CurveTween(curve: Curves.easeInOutCubic)),
        weight: 72,
      ),
    ]).animate(_beatController);

    _ripple1Animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ripple1Controller,
        curve: const Interval(0.0, 0.4, curve: Curves.easeOut),
      ),
    );

    _ripple2Animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ripple2Controller,
        curve: const Interval(0.1, 0.5, curve: Curves.easeOut),
      ),
    );

    _variantAnimation = IntTween(begin: 0, end: widget.heartVariants.length - 1)
        .animate(CurvedAnimation(
      parent: _beatController,
      curve: const Interval(0.0, 0.25, curve: Curves.easeInOut),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_scaleAnimation, _ripple1Animation, _ripple2Animation]),
      builder: (context, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer ripple
            if (_ripple2Animation.value > 0)
              Transform.scale(
                scale: 1 + _ripple2Animation.value * 0.8,
                child: Container(
                  width: widget.size ?? 100,
                  height: widget.size ?? 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.red.withOpacity(0.15 * (1 - _ripple2Animation.value)),
                      width: 2,
                    ),
                  ),
                ),
              ),
            // Inner ripple
            if (_ripple1Animation.value > 0)
              Transform.scale(
                scale: 1 + _ripple1Animation.value * 0.5,
                child: Container(
                  width: widget.size ?? 100,
                  height: widget.size ?? 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.withOpacity(0.08 * (1 - _ripple1Animation.value)),
                  ),
                ),
              ),
            // Main heart
            Transform.scale(
              scale: _scaleAnimation.value,
              child: Image.asset(
                widget.heartVariants[_variantAnimation.value],
                width: widget.size ?? 100,
                height: widget.size ?? 100,
                fit: BoxFit.contain,
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _beatController.dispose();
    _ripple1Controller.dispose();
    _ripple2Controller.dispose();
    super.dispose();
  }
}
