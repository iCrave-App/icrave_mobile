import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:icrave_mobile/utils/constants/crave_colors.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

class VoiceBioPlayerWidget extends StatefulWidget {
  final String audioUrl;
  final int durationSeconds;
  final bool isCompact;
  final bool isLightMode;
  final VoidCallback? onDelete;

  const VoiceBioPlayerWidget({
    Key? key,
    required this.audioUrl,
    this.durationSeconds = 0,
    this.isCompact = false,
    this.isLightMode = false,
    this.onDelete,
  }) : super(key: key);

  @override
  State<VoiceBioPlayerWidget> createState() => _VoiceBioPlayerWidgetState();
}

class _VoiceBioPlayerWidgetState extends State<VoiceBioPlayerWidget>
    with SingleTickerProviderStateMixin {
  late final AudioPlayer _audioPlayer;
  late final AnimationController _waveController;

  StreamSubscription? _durationSubscription;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _playerStateSubscription;

  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  // Waveform bar static height multipliers for aesthetic visual rhythm
  final List<double> _waveformHeights = const [
    0.35, 0.65, 0.90, 0.45, 0.80, 1.0, 0.60, 0.85, 0.40, 0.70,
    0.95, 0.50, 0.75, 0.35, 0.85, 0.60, 0.90, 0.40, 0.65, 0.30
  ];

  Source _getAudioSource(String raw) {
    final clean = raw.trim();
    if (clean.startsWith('http://') || clean.startsWith('https://')) {
      return UrlSource(clean.replaceFirst(RegExp(r'^http://', caseSensitive: false), 'https://'));
    } else if (clean.startsWith('/uploads/') || clean.startsWith('uploads/')) {
      final base = CraveEndpoints.baseUrl.replaceAll('/api/v1', '').replaceAll(RegExp(r'/+$'), '');
      final full = clean.startsWith('/') ? '$base$clean' : '$base/$clean';
      return UrlSource(full);
    } else {
      final localPath = clean.replaceFirst(RegExp(r'^file://'), '');
      return DeviceFileSource(localPath);
    }
  }

  @override
  void initState() {
    super.initState();
    final initialSecs = widget.durationSeconds > 0 ? widget.durationSeconds : 15;
    _duration = Duration(seconds: initialSecs);
    _audioPlayer = AudioPlayer();
    _configureAudioPlayer();

    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _initAudioListeners();
  }

  Future<void> _configureAudioPlayer() async {
    try {
      await _audioPlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gain,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.defaultToSpeaker,
            },
          ),
        ),
      );
    } catch (e) {
      debugPrint('Error configuring audio player context: $e');
    }
  }

  void _initAudioListeners() {
    _durationSubscription = _audioPlayer.onDurationChanged.listen((dur) {
      if (mounted && dur.inSeconds > 0) {
        setState(() {
          _duration = dur;
        });
      }
    });

    _positionSubscription = _audioPlayer.onPositionChanged.listen((pos) {
      if (mounted) {
        setState(() {
          _position = pos;
        });
      }
    });

    _playerStateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      final playing = state == PlayerState.playing;
      setState(() {
        _isPlaying = playing;
      });

      if (playing) {
        _waveController.repeat(reverse: true);
      } else {
        _waveController.stop();
        if (state == PlayerState.completed) {
          setState(() {
            _position = Duration.zero;
          });
        }
      }
    });
  }

  @override
  void didUpdateWidget(VoiceBioPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioUrl != widget.audioUrl || oldWidget.durationSeconds != widget.durationSeconds) {
      _audioPlayer.stop();
      setState(() {
        _isPlaying = false;
        _position = Duration.zero;
        final initialSecs = widget.durationSeconds > 0 ? widget.durationSeconds : 15;
        _duration = Duration(seconds: initialSecs);
      });
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _durationSubscription?.cancel();
    _positionSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _audioPlayer.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    final raw = widget.audioUrl.trim();
    if (raw.isEmpty) return;

    try {
      if (_isPlaying) {
        await _audioPlayer.pause();
      } else {
        if (_position >= _duration && _duration > Duration.zero) {
          await _audioPlayer.seek(Duration.zero);
        }
        final source = _getAudioSource(raw);
        await _audioPlayer.play(source);
      }
    } catch (e) {
      debugPrint('Error playing voice bio audio: $e');
    }
  }

  String _formatDisplayDuration(Duration d, {bool isPosition = false}) {
    if (d == Duration.zero && !isPosition) {
      final fallbackSecs = widget.durationSeconds > 0 ? widget.durationSeconds : 15;
      return "0:${fallbackSecs.toString().padLeft(2, '0')}";
    }
    final mins = d.inMinutes;
    final secs = d.inSeconds % 60;
    return "$mins:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isCompact) {
      return _buildCompactPill(context);
    }
    return _buildExpandedCard(context);
  }

  /// Compact Pill for Card Overlay on HomeScreen Discovery
  Widget _buildCompactPill(BuildContext context) {
    final progress = _duration.inMilliseconds > 0
        ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.65),
        borderRadius: BorderRadius.circular(24.r),
        border: Border.all(
          color: const Color(0xFFFF2A54).withOpacity(0.55),
          width: 1.1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF2A54).withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Play / Pause Circle Button
          GestureDetector(
            onTap: _togglePlayPause,
            child: Container(
              width: 28.w,
              height: 28.w,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [Color(0xFFFF2A54), Color(0xFFC71585)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Icon(
                  _isPlaying ? PhosphorIconsFill.pause : PhosphorIconsFill.play,
                  color: Colors.white,
                  size: 13.sp,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),

          // Mini Animated Waveform Bars
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, _) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(10, (index) {
                  final baseHeight = _waveformHeights[index % _waveformHeights.length];
                  final heightFactor = _isPlaying
                      ? (baseHeight * (0.6 + 0.4 * _waveController.value))
                      : (index <= (progress * 10).floor() ? baseHeight : baseHeight * 0.4);

                  return Container(
                    margin: EdgeInsets.symmetric(horizontal: 1.2.w),
                    width: 2.2.w,
                    height: (14.h * heightFactor).clamp(3.0, 16.0),
                    decoration: BoxDecoration(
                      color: _isPlaying
                          ? const Color(0xFFFF2A54)
                          : (index <= (progress * 10).floor()
                              ? Colors.white
                              : Colors.white.withOpacity(0.35)),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  );
                }),
              );
            },
          ),
          SizedBox(width: 8.w),

          // Timer display
          Text(
            _isPlaying ? _formatDisplayDuration(_position, isPosition: true) : _formatDisplayDuration(_duration),
            style: TextStyle(
              color: Colors.white,
              fontSize: 11.sp,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// Full Card for Profile Screen & Profile Info Modal
  Widget _buildExpandedCard(BuildContext context) {
    final progress = _duration.inMilliseconds > 0
        ? (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    final bgColor = widget.isLightMode
        ? const Color(0xFFFFF0F3)
        : const Color(0xFF1E1019);

    final borderColor = widget.isLightMode
        ? const Color(0xFFFFB3C1)
        : const Color(0xFFFF2A54).withOpacity(0.35);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: borderColor, width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF2A54).withOpacity(widget.isLightMode ? 0.08 : 0.2),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row with Voice Bio title and optional Delete
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(6.w),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF2A54).withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  PhosphorIconsFill.microphone,
                  color: const Color(0xFFFF2A54),
                  size: 16.sp,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                "Voice Bio",
                style: TextStyle(
                  color: widget.isLightMode ? CraveColors.black : Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              if (widget.onDelete != null)
                GestureDetector(
                  onTap: widget.onDelete,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(PhosphorIconsFill.trash, color: Colors.redAccent, size: 12.sp),
                        SizedBox(width: 4.w),
                        Text(
                          "Remove",
                          style: TextStyle(
                            color: Colors.redAccent,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          SizedBox(height: 12.h),

          // Player bar: Play button + Waveform visualizer + Time
          Row(
            children: [
              GestureDetector(
                onTap: _togglePlayPause,
                child: Container(
                  width: 42.w,
                  height: 42.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF2A54), Color(0xFFC71585)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF2A54).withOpacity(0.4),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      _isPlaying ? PhosphorIconsFill.pause : PhosphorIconsFill.play,
                      color: Colors.white,
                      size: 20.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),

              // Waveform Bars Expanded
              Expanded(
                child: AnimatedBuilder(
                  animation: _waveController,
                  builder: (context, _) {
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: List.generate(_waveformHeights.length, (index) {
                        final baseHeight = _waveformHeights[index];
                        final heightFactor = _isPlaying
                            ? (baseHeight * (0.45 + 0.55 * _waveController.value))
                            : baseHeight;
                        final isPassed = index <= (progress * _waveformHeights.length).floor();

                        return Container(
                          width: 3.5.w,
                          height: (26.h * heightFactor).clamp(4.0, 28.0),
                          decoration: BoxDecoration(
                            color: isPassed
                                ? const Color(0xFFFF2A54)
                                : (widget.isLightMode
                                    ? Colors.grey.shade300
                                    : Colors.white.withOpacity(0.2)),
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                        );
                      }),
                    );
                  },
                ),
              ),
              SizedBox(width: 12.w),

              // Time indicator
              Text(
                "${_formatDisplayDuration(_position, isPosition: true)} / ${_formatDisplayDuration(_duration)}",
                style: TextStyle(
                  color: widget.isLightMode ? Colors.grey.shade700 : Colors.white70,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
