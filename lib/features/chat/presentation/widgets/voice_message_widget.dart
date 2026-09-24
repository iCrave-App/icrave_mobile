import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:get/get.dart';
import 'package:icrave_mobile/features/chat/data/message.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_text_styles.dart';

import 'dart:io';

class VoiceMessageWidget extends StatefulWidget {
  final Message message;

  const VoiceMessageWidget({Key? key, required this.message}) : super(key: key);

  @override
  State<VoiceMessageWidget> createState() => _VoiceMessageWidgetState();
}

class _VoiceMessageWidgetState extends State<VoiceMessageWidget> with TickerProviderStateMixin {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  late AnimationController _waveController;
  late Animation<double> _waveAnimation;

  @override
  void initState() {
    super.initState();
    final d = widget.message.body['duration'];
    if (d is int && d > 0) {
      _duration = Duration(seconds: d);
    } else if (d is double && d > 0) {
      _duration = Duration(seconds: d.toInt());
    }
    _setupAudioPlayer();
    _setupAnimations();
  }

  void _setupAnimations() {
    _waveController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _waveAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _waveController, curve: Curves.easeInOut),
    );
  }

  void _setupAudioPlayer() {
    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted && duration > Duration.zero) {
        setState(() {
          _duration = duration;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          _position = position;
        });
      }
    });

    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlaying = state == PlayerState.playing;
        });
      }
      
      if (state == PlayerState.playing) {
        _waveController.repeat(reverse: true);
      } else {
        _waveController.stop();
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
      }
      _waveController.stop();
    });
  }

  void _togglePlayPause() async {
    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        String? audioPath = widget.message.audioPath ??
            widget.message.body['localPath'] ??
            widget.message.file?.path ??
            widget.message.body['remoteUrl'] ??
            widget.message.body['remotePath'] ??
            widget.message.body['url'];

        if (audioPath == null || audioPath.isEmpty) {
          debugPrint('No audio path available to play');
          return;
        }

        if (audioPath.startsWith('http://') || audioPath.startsWith('https://')) {
          await _audioPlayer.play(UrlSource(audioPath));
        } else {
          final file = File(audioPath);
          if (await file.exists()) {
            await _audioPlayer.play(DeviceFileSource(audioPath));
          } else {
            final remote = widget.message.body['remoteUrl'] ??
                widget.message.body['remotePath'] ??
                widget.message.body['url'];
            if (remote != null &&
                (remote.toString().startsWith('http://') ||
                    remote.toString().startsWith('https://'))) {
              await _audioPlayer.play(UrlSource(remote.toString()));
            } else {
              debugPrint('Audio file does not exist locally: $audioPath');
            }
          }
        }
      }
    } catch (e) {
      debugPrint('Error toggling voice note playback: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isSent = widget.message.direction == MessageDirection.SEND;
    
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isSent ? Colors.white.withOpacity(0.1) : Colors.grey[100],
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isSent ? Colors.white.withOpacity(0.2) : CraveColors.dark_red,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 20.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _buildWaveform(isSent),
                    ),
                    SizedBox(width: 8.w),
                    Text(
                      _formatDuration(_isPlaying ? _position : _duration),
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: isSent ? Colors.white70 : Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(width: 8.w),
          Icon(
            Icons.mic,
            size: 16.sp,
            color: isSent ? Colors.white70 : Colors.grey[600],
          ),
        ],
      ),
    );
  }

  Widget _buildWaveform(bool isSent) {
    return AnimatedBuilder(
      animation: _waveAnimation,
      builder: (context, child) {
        return Row(
          children: List.generate(20, (index) {
            final height = _isPlaying 
                ? (10 + (index % 3) * 5) * _waveAnimation.value
                : 8.0 + (index % 4) * 2;
            return Container(
              width: 2.w,
              height: height.h,
              margin: EdgeInsets.symmetric(horizontal: 1.w),
              decoration: BoxDecoration(
                color: _getWaveColor(isSent, index),
                borderRadius: BorderRadius.circular(1.r),
              ),
            );
          }),
        );
      },
    );
  }

  Color _getWaveColor(bool isSent, int index) {
    final progress = _duration.inMilliseconds > 0
        ? _position.inMilliseconds / _duration.inMilliseconds
        : 0.0;
    final waveProgress = (index / 20);
    
    if (waveProgress <= progress) {
      return isSent ? Colors.white : CraveColors.dark_red;
    } else {
      return isSent ? Colors.white.withOpacity(0.3) : Colors.grey[400]!;
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  @override
  void dispose() {
    _waveController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }
}

