import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';

class OnlineStatusIndicator extends StatelessWidget {
  final bool isOnline;
  final double size;

  const OnlineStatusIndicator({
    Key? key,
    required this.isOnline,
    this.size = 12,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.r,
      height: size.r,
      decoration: BoxDecoration(
        color: isOnline ? Colors.green : Colors.grey,
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white,
          width: 2.w,
        ),
      ),
    );
  }
}

class UserAvatarWithStatus extends StatelessWidget {
  final String? avatarUrl;
  final bool isOnline;
  final double radius;
  final String? fallbackText;

  const UserAvatarWithStatus({
    Key? key,
    this.avatarUrl,
    required this.isOnline,
    this.radius = 20,
    this.fallbackText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: radius.r,
          backgroundColor: CraveColors.dark_red.withOpacity(0.1),
          child: avatarUrl != null && avatarUrl!.isNotEmpty
              ? ClipOval(
                  child: Image.network(
                    avatarUrl!,
                    width: (radius * 2).r,
                    height: (radius * 2).r,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildFallback(),
                  ),
                )
              : _buildFallback(),
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: OnlineStatusIndicator(
            isOnline: isOnline,
            size: radius * 0.6,
          ),
        ),
      ],
    );
  }

  Widget _buildFallback() {
    return fallbackText != null && fallbackText!.isNotEmpty
        ? Text(
            fallbackText![0].toUpperCase(),
            style: TextStyle(
              color: CraveColors.dark_red,
              fontSize: radius.sp * 0.8,
              fontWeight: FontWeight.bold,
            ),
          )
        : Icon(
            Icons.person,
            size: radius.sp,
            color: CraveColors.dark_red,
          );
  }
}