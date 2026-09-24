import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/explore/data/flash_craving_model.dart';
import 'package:icrave_mobile/features/explore/presentation/controllers/flash_cravings_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class FlashCravingCard extends StatefulWidget {
  final FlashCravingModel craving;

  const FlashCravingCard({super.key, required this.craving});

  @override
  State<FlashCravingCard> createState() => _FlashCravingCardState();
}

class _FlashCravingCardState extends State<FlashCravingCard> {
  late Timer _timer;
  late int _remainingSecs;

  @override
  void initState() {
    super.initState();
    _remainingSecs = widget.craving.remainingSeconds;
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && _remainingSecs > 0) {
        setState(() {
          _remainingSecs = (widget.craving.expiresAt.difference(DateTime.now()).inSeconds).clamp(0, 86400);
        });
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String _formatTime() {
    if (_remainingSecs <= 0) return "Expired";
    final hours = _remainingSecs ~/ 3600;
    final mins = (_remainingSecs % 3600) ~/ 60;
    return "${hours}h ${mins}m left";
  }

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'food':
        return Colors.amber;
      case 'nightlife':
      case 'cocktails':
        return Colors.purpleAccent;
      case 'dinner':
        return const Color(0xFFFF2A54);
      case 'fitness':
        return Colors.greenAccent;
      case 'events':
        return Colors.pinkAccent;
      case 'coffee':
        return Colors.orangeAccent;
      case 'travel':
        return Colors.lightBlueAccent;
      case 'movies':
      case 'cinema':
        return Colors.indigoAccent;
      case 'spontaneous':
        return Colors.tealAccent;
      default:
        return CraveColors.primaryColor;
    }
  }

  String _getCategoryEmoji(String cat) {
    switch (cat.toLowerCase()) {
      case 'coffee':
        return '☕';
      case 'cocktails':
      case 'nightlife':
        return '🍸';
      case 'dinner':
        return '🍣';
      case 'food':
        return '🍕';
      case 'cinema':
      case 'movies':
        return '🎬';
      case 'fitness':
        return '💪';
      case 'events':
        return '🎟️';
      case 'spontaneous':
        return '⚡';
      case 'travel':
        return '✈️';
      default:
        return '🔥';
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FlashCravingsController>();
    final catColor = _getCategoryColor(widget.craving.category);

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1318),
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: catColor.withOpacity(0.25),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: catColor.withOpacity(0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header + Burning Countdown Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20.r,
                backgroundColor: const Color(0xFF2E1822),
                backgroundImage: widget.craving.user.avatar.isNotEmpty
                    ? CachedNetworkImageProvider(widget.craving.user.avatar)
                    : null,
                child: widget.craving.user.avatar.isEmpty
                    ? Text(
                        widget.craving.user.firstName.isNotEmpty ? widget.craving.user.firstName[0] : 'C',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14.sp),
                      )
                    : null,
              ),
              SizedBox(width: 10.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "${widget.craving.user.firstName}, ${widget.craving.user.age}",
                          style: CraveTextStyles.body3(context).copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Icon(PhosphorIconsFill.checkCircle, color: CraveColors.primaryColor, size: 14.sp),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Icon(PhosphorIconsFill.mapPin, color: CraveColors.pinkColor, size: 11.sp),
                        SizedBox(width: 3.w),
                        Text(
                          widget.craving.distanceFormatted,
                          style: CraveTextStyles.caption2(context).copyWith(
                            color: Colors.white60,
                            fontSize: 11.sp,
                          ),
                        ),
                        if (widget.craving.locationName.isNotEmpty) ...[
                          Text(" • ", style: TextStyle(color: Colors.white38, fontSize: 10.sp)),
                          Expanded(
                            child: Text(
                              widget.craving.locationName,
                              style: CraveTextStyles.caption2(context).copyWith(
                                color: Colors.white60,
                                fontSize: 11.sp,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),

              // Burning Timer Badge
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4A0F1D),
                      const Color(0xFF2A0914),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: CraveColors.primaryColor.withOpacity(0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text("🔥", style: TextStyle(fontSize: 12.sp)),
                    SizedBox(width: 4.w),
                    Text(
                      _formatTime(),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 14.h),

          // The Craving Quote Box
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.04),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: Colors.white.withOpacity(0.06)),
            ),
            child: Text(
              "\"${widget.craving.cravingText}\"",
              style: CraveTextStyles.body2(context).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
                height: 1.35,
              ),
            ),
          ),

          SizedBox(height: 14.h),

          // Action Row: "I Crave This Too!" CTA
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                decoration: BoxDecoration(
                  color: catColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: catColor.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_getCategoryEmoji(widget.craving.category), style: TextStyle(fontSize: 10.sp)),
                    SizedBox(width: 4.w),
                    Text(
                      widget.craving.category.toUpperCase(),
                      style: TextStyle(
                        color: catColor,
                        fontSize: 9.sp,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              if (widget.craving.responseCount > 0)
                Text(
                  "🔥 ${widget.craving.responseCount} cravers interested",
                  style: TextStyle(color: Colors.white54, fontSize: 10.sp),
                ),
              const Spacer(),

              // "I Crave This Too" Button
              if (!widget.craving.isMyCraving)
                ElevatedButton(
                  onPressed: () => controller.respondToCraving(widget.craving),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: widget.craving.hasResponded ? Colors.white12 : CraveColors.primaryColor,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
                    elevation: widget.craving.hasResponded ? 0 : 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.craving.hasResponded ? "Connected" : "I Crave This Too! 🔥",
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    "Your Craving",
                    style: TextStyle(color: Colors.white70, fontSize: 11.sp, fontWeight: FontWeight.w600),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
