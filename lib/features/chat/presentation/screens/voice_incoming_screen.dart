import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/domain/models/voice_call_invite.dart';
import 'package:icrave_mobile/features/chat/presentation/controllers/voice_call_invitation_controller.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VoiceIncomingScreen extends StatefulWidget {
  static const String path = '/voiceIncomingScreen';

  VoiceIncomingScreen({super.key});

  @override
  State<VoiceIncomingScreen> createState() => _VoiceIncomingScreenState();
}

class _VoiceIncomingScreenState extends State<VoiceIncomingScreen>
    with TickerProviderStateMixin {
  final VoiceCallInvitationController invitationController =
      Get.find<VoiceCallInvitationController>();
  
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
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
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
    final VoiceCallInvite invite = Get.arguments['invite'] as VoiceCallInvite;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              CraveColors.dark_red.withOpacity(0.9),
              CraveColors.dark_red,
              Colors.black.withOpacity(0.8),
            ],
          ),
        ),
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                children: [
                  _buildHeader(context),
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
                        _buildActions(context),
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

  Widget _buildHeader(BuildContext context) {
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

  Widget _buildCallerAvatar(VoiceCallInvite invite) {
    final avatar = _sanitizeUrl(invite.callerAvatarUrl);
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 160.w,
            height: 160.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: CircleAvatar(
              radius: 80.r,
              backgroundColor: Colors.white.withOpacity(0.1),
              child: ClipOval(
                child: avatar != null && avatar.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: avatar,
                        fit: BoxFit.cover,
                        width: 160.w,
                        height: 160.w,
                        errorWidget: (_, __, ___) => Icon(
                          PhosphorIcons.user(PhosphorIconsStyle.light),
                          color: Colors.white,
                          size: 80.sp,
                        ),
                      )
                    : Icon(
                        PhosphorIcons.user(PhosphorIconsStyle.light),
                        color: Colors.white,
                        size: 80.sp,
                      ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCallerName(BuildContext context, VoiceCallInvite invite) {
    return Text(
      invite.callerName,
      style: CraveTextStyles.headLine1(context).copyWith(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        fontSize: 28.sp,
        shadows: [
          Shadow(
            color: Colors.black.withOpacity(0.5),
            offset: Offset(0, 2),
            blurRadius: 4,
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
          opacity: 0.5 + 0.5 * _pulseController.value,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                PhosphorIcons.phone(PhosphorIconsStyle.light),
                color: Colors.white70,
                size: 16.sp,
              ),
              SizedBox(width: 8.w),
              Text(
                'Incoming voice call…',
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

  Widget _buildActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _roundButton(
          color: Colors.red.shade600,
          icon: PhosphorIcons.phoneSlash(PhosphorIconsStyle.fill),
          onTap: invitationController.declineInvite,
          label: 'Decline',
        ),
        _roundButton(
          color: Colors.green.shade600,
          icon: PhosphorIcons.phoneCall(PhosphorIconsStyle.fill),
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
            width: 80.w,
            height: 80.w,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 8),
                ),
                BoxShadow(
                  color: color.withOpacity(0.3),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 36.sp,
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
    if (url.startsWith('http://')) {
      return url.replaceFirst('http://', 'https://');
    }
    return url;
  }
}
