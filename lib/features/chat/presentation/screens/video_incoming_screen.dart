import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/models/video_call_invite.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/video_call_invitation_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VideoIncomingScreen extends StatefulWidget {
  static const String path = '/videoIncomingScreen';

  VideoIncomingScreen({super.key});

  @override
  State<VideoIncomingScreen> createState() => _VideoIncomingScreenState();
}

class _VideoIncomingScreenState extends State<VideoIncomingScreen>
    with TickerProviderStateMixin {
  final VideoCallInvitationController invitationController =
      Get.find<VideoCallInvitationController>();
  
  late AnimationController _pulseController;
  late AnimationController _fadeController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    SoundService.instance.playCallRingtone();
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    SoundService.instance.stopCallRingtone();
    _pulseController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final VideoCallInvite? invite = Get.arguments?['invite'] as VideoCallInvite?;
    
    if (invite == null) {
      return Scaffold(
        body: Center(
          child: Text('Invalid call invitation'),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade800,
              Colors.black,
              Colors.indigo.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                children: [
                  _buildHeader(),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildCallerAvatar(invite),
                        SizedBox(height: 32.h),
                        _buildCallerName(context, invite),
                        SizedBox(height: 16.h),
                        _buildPulsingText(),
                        SizedBox(height: 80.h),
                        _buildActions(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Align(
      alignment: Alignment.topLeft,
      child: IconButton(
        icon: Icon(
          PhosphorIcons.x(PhosphorIconsStyle.light),
          color: Colors.white,
          size: 28.sp,
        ),
        onPressed: invitationController.declineInvite,
      ),
    );
  }

  Widget _buildCallerAvatar(VideoCallInvite invite) {
    final avatar = _sanitizeUrl(invite.callerAvatarUrl);
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 180.w,
            height: 180.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  Colors.purple.withOpacity(0.3),
                  Colors.blue.withOpacity(0.3),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.purple.withOpacity(0.4),
                  blurRadius: 30,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: Colors.blue.withOpacity(0.3),
                  blurRadius: 50,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 90.r,
              backgroundColor: Colors.white.withOpacity(0.1),
              child: ClipOval(
                child: avatar != null && avatar.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: avatar,
                        fit: BoxFit.cover,
                        width: 180.w,
                        height: 180.w,
                        errorWidget: (_, __, ___) => Icon(
                          PhosphorIcons.userCircle(PhosphorIconsStyle.light),
                          color: Colors.white,
                          size: 90.sp,
                        ),
                      )
                    : Icon(
                        PhosphorIcons.userCircle(PhosphorIconsStyle.light),
                        color: Colors.white,
                        size: 90.sp,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCallerName(BuildContext context, VideoCallInvite invite) {
    return Text(
      invite.callerName ?? 'Unknown Caller',
      style: CraveTextStyles.headLine1(context).copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 30.sp,
        shadows: [
          Shadow(
            color: Colors.purple.withOpacity(0.5),
            offset: Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }

  Widget _buildPulsingText() {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Opacity(
          opacity: 0.6 + 0.4 * _pulseController.value,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIcons.videoCamera(PhosphorIconsStyle.light),
                color: Colors.white70,
                size: 18.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Incoming video call…',
                style: CraveTextStyles.caption1(context).copyWith(
                  color: Colors.white70,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _roundButton(
          color: Colors.red.shade600,
          icon: PhosphorIcons.videoCameraSlash(PhosphorIconsStyle.fill),
          onTap: invitationController.declineInvite,
          label: 'Decline',
        ),
        _roundButton(
          color: Colors.green.shade600,
          icon: PhosphorIcons.videoCamera(PhosphorIconsStyle.fill),
          onTap: invitationController.acceptInvite,
          label: 'Accept',
        ),
      ],
    );
  }

  Widget _roundButton({
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
    required String label,
  }) {
    return Column(
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: 85.w,
            height: 85.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: color.withOpacity(0.4),
                  blurRadius: 25,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 38.sp,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String? _sanitizeUrl(String? url) {
    if (url == null || url.isEmpty) {
      return null;
    }
    try {
      if (url.startsWith('http://')) {
        return url.replaceFirst('http://', 'https://');
      }
      return url;
    } catch (e) {
      return null;
    }
  }
}
