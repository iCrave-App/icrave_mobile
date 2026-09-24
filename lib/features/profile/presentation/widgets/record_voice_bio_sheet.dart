import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart' as dio;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:http_parser/http_parser.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:record/record.dart';
import 'package:icrave_mobile/features/auth/data/user_data.dart';
import 'package:icrave_mobile/utils/constants/crave_constants.dart';
import 'package:icrave_mobile/utils/constants/crave_endpoints.dart';
import 'package:icrave_mobile/utils/services/backend/api.dart';
import 'package:icrave_mobile/utils/services/local_storage/secure_storage_service.dart';
import 'package:icrave_mobile/utils/widgets/dialogs.dart';

class RecordVoiceBioSheet extends StatefulWidget {
  final Function(UserData updatedUser)? onSaved;

  const RecordVoiceBioSheet({Key? key, this.onSaved}) : super(key: key);

  static Future<void> show(BuildContext context, {Function(UserData)? onSaved}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RecordVoiceBioSheet(onSaved: onSaved),
    );
  }

  @override
  State<RecordVoiceBioSheet> createState() => _RecordVoiceBioSheetState();
}

class _RecordVoiceBioSheetState extends State<RecordVoiceBioSheet>
    with SingleTickerProviderStateMixin {
  final Api _api = Get.find<Api>();
  final SecureStorageService _storage = SecureStorageService();
  final AudioPlayer _previewPlayer = AudioPlayer();
  final AudioRecorder _audioRecorder = AudioRecorder();

  late final AnimationController _pulseController;
  Timer? _recordingTimer;

  bool _isRecording = false;
  bool _hasRecorded = false;
  bool _isUploading = false;
  bool _isPlayingPreview = false;

  int _recordingSeconds = 0;
  final int _maxSeconds = 30;
  String? _recordedFilePath;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _previewPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _isPlayingPreview = state == PlayerState.playing;
        });
        if (state == PlayerState.playing) {
          _pulseController.repeat(reverse: true);
        } else if (!_isRecording) {
          _pulseController.stop();
        }
      }
    });

    _previewPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          _isPlayingPreview = false;
        });
        if (!_isRecording) {
          _pulseController.stop();
        }
      }
    });
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _pulseController.dispose();
    _audioRecorder.dispose();
    _previewPlayer.stop();
    _previewPlayer.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    final status = await Permission.microphone.request();
    if (!status.isGranted) {
      showError("Microphone permission is required to record a voice bio.");
      return;
    }

    try {
      if (!await _audioRecorder.hasPermission()) {
        showError("Microphone permission is required to record a voice bio.");
        return;
      }

      if (_isPlayingPreview) {
        await _previewPlayer.stop();
      }

      final tempDir = await getTemporaryDirectory();
      final path = "${tempDir.path}/voice_bio_${DateTime.now().millisecondsSinceEpoch}.m4a";
      _recordedFilePath = path;

      await _audioRecorder.start(
        const RecordConfig(encoder: AudioEncoder.aacLc),
        path: path,
      );

      setState(() {
        _isRecording = true;
        _hasRecorded = false;
        _recordingSeconds = 0;
      });

      _pulseController.repeat(reverse: true);

      _recordingTimer?.cancel();
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        setState(() {
          _recordingSeconds++;
        });

        if (_recordingSeconds >= _maxSeconds) {
          _stopRecording();
        }
      });
    } catch (e) {
      showError("Failed to start recording: $e");
      setState(() {
        _isRecording = false;
      });
      _recordingTimer?.cancel();
      _pulseController.stop();
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    _pulseController.stop();

    try {
      final recordedPath = await _audioRecorder.stop();
      final finalPath = recordedPath ?? _recordedFilePath;

      if (_recordingSeconds < 2) {
        showError("Recording is too short. Please speak for at least 2 seconds.");
        setState(() {
          _isRecording = false;
          _hasRecorded = false;
          _recordingSeconds = 0;
        });
        return;
      }

      if (finalPath != null) {
        final file = File(finalPath);
        if (await file.exists() && await file.length() > 0) {
          _recordedFilePath = finalPath;
          setState(() {
            _isRecording = false;
            _hasRecorded = true;
          });
          return;
        }
      }

      showError("Failed to capture audio from microphone.");
      setState(() {
        _isRecording = false;
        _hasRecorded = false;
      });
    } catch (e) {
      showError("Failed to stop recording: $e");
      setState(() {
        _isRecording = false;
      });
    }
  }

  Future<void> _togglePreview() async {
    if (_recordedFilePath == null) return;

    try {
      if (_isPlayingPreview) {
        await _previewPlayer.pause();
      } else {
        final file = File(_recordedFilePath!);
        if (await file.exists()) {
          await _previewPlayer.play(DeviceFileSource(_recordedFilePath!));
        } else {
          showError("Recorded audio file not found. Please re-record.");
        }
      }
    } catch (e) {
      debugPrint("Error playing preview: $e");
      showError("Unable to play audio preview: $e");
    }
  }

  Future<void> _saveAndUpload() async {
    if (_recordedFilePath == null || _recordingSeconds <= 0) return;

    final file = File(_recordedFilePath!);
    if (!await file.exists() || await file.length() == 0) {
      showError("Recorded file is empty. Please re-record.");
      return;
    }

    if (_isPlayingPreview) {
      await _previewPlayer.stop();
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final formData = dio.FormData.fromMap({
        'duration': _recordingSeconds.toString(),
        'file': await dio.MultipartFile.fromFile(
          _recordedFilePath!,
          filename: 'voice_bio.m4a',
          contentType: MediaType('audio', 'm4a'),
        ),
      });

      final response = await _api.dio.post(
        CraveEndpoints.voiceBio,
        data: formData,
      );

      final responseData = response.data;
      if (responseData != null && responseData['data'] != null) {
        final updatedUserJson = responseData['data'];
        final updatedUserData = UserData.fromJson(updatedUserJson);

        // Update local session
        await _storage.setStringValue(
          CraveConstants.userData,
          jsonEncode(updatedUserData.toJson()),
        );

        if (Get.isRegistered<UserData>()) {
          Get.delete<UserData>();
        }
        Get.put<UserData>(updatedUserData);

        widget.onSaved?.call(updatedUserData);
        Navigator.of(context).pop();
        showSuccess("Voice bio published successfully! ✨");
      } else {
        throw Exception("Server returned empty user profile");
      }
    } catch (e) {
      showError("Failed to upload voice bio: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  String _formatTimer(int secs) {
    final m = secs ~/ 60;
    final s = secs % 60;
    return "$m:${s.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF140A10),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        border: Border.all(
          color: const Color(0xFFFF2A54).withOpacity(0.3),
          width: 1.2,
        ),
      ),
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 32.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 44.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 18.h),

          // Title & prompt
          Text(
            "Record Your Voice Bio",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6.h),
          Text(
            "Profiles with voice bios get 3x more cravings! Introduce yourself, share a passion, or say what makes you smile.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 13.sp,
              height: 1.4,
            ),
          ),
          SizedBox(height: 24.h),

          // Pulsating Record / Playback Area
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, _) {
              final scale = (_isRecording || _isPlayingPreview) ? (1.0 + 0.12 * _pulseController.value) : 1.0;
              final glowColor = (_isRecording || _isPlayingPreview)
                  ? const Color(0xFFFF2A54).withOpacity(0.4 + 0.3 * _pulseController.value)
                  : (_hasRecorded ? const Color(0xFFFF2A54).withOpacity(0.2) : Colors.transparent);

              return Container(
                width: 120.w,
                height: 120.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: const Color(0xFF26101D),
                  boxShadow: [
                    BoxShadow(
                      color: glowColor,
                      blurRadius: 28,
                      spreadRadius: 4,
                    ),
                  ],
                  border: Border.all(
                    color: (_isRecording || _isPlayingPreview)
                        ? const Color(0xFFFF2A54)
                        : (_hasRecorded ? const Color(0xFFFF2A54).withOpacity(0.7) : Colors.white24),
                    width: 3,
                  ),
                ),
                child: Center(
                  child: Transform.scale(
                    scale: scale,
                    child: GestureDetector(
                      onTap: () {
                        if (_isUploading) return;
                        if (_isRecording) {
                          _stopRecording();
                        } else if (_hasRecorded) {
                          _togglePreview();
                        } else {
                          _startRecording();
                        }
                      },
                      child: Container(
                        width: 80.w,
                        height: 80.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: _isRecording
                                ? [const Color(0xFFFF2A54), const Color(0xFFFF6584)]
                                : (_hasRecorded
                                    ? (_isPlayingPreview
                                        ? [const Color(0xFFFF2A54), const Color(0xFF990022)]
                                        : [const Color(0xFFFF2A54), const Color(0xFFFF6584)])
                                    : [const Color(0xFFFF2A54), const Color(0xFFC71585)]),
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF2A54).withOpacity(0.4),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Icon(
                            _isRecording
                                ? PhosphorIconsFill.stop
                                : (_hasRecorded
                                    ? (_isPlayingPreview ? PhosphorIconsFill.pause : PhosphorIconsFill.play)
                                    : PhosphorIconsFill.microphone),
                            color: Colors.white,
                            size: 34.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          SizedBox(height: 16.h),

          // Timer Status
          Text(
            _isRecording
                ? "Recording... ${_formatTimer(_recordingSeconds)} / 0:30"
                : (_hasRecorded
                    ? (_isPlayingPreview
                        ? "Playing preview... • Tap to Pause"
                        : "Recorded ${_formatTimer(_recordingSeconds)} • Tap to Preview")
                    : "Tap mic to start (max 30s)"),
            style: TextStyle(
              color: _isRecording
                  ? const Color(0xFFFF2A54)
                  : (_hasRecorded ? const Color(0xFFFF6584) : Colors.white60),
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 24.h),

          // Action Buttons
          if (_hasRecorded) ...[
            Row(
              children: [
                // Re-record button
                Expanded(
                  flex: 1,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.white.withOpacity(0.3)),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: _isUploading ? null : _startRecording,
                    icon: Icon(PhosphorIconsFill.arrowsCounterClockwise, color: Colors.white, size: 16.sp),
                    label: Text("Re-record", style: TextStyle(color: Colors.white, fontSize: 14.sp)),
                  ),
                ),
                SizedBox(width: 12.w),

                // Save button
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF2A54),
                      padding: EdgeInsets.symmetric(vertical: 14.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14.r),
                      ),
                    ),
                    onPressed: _isUploading ? null : _saveAndUpload,
                    child: _isUploading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(PhosphorIconsFill.checkCircle, color: Colors.white, size: 18.sp),
                              SizedBox(width: 6.w),
                              Text(
                                "Publish Voice Bio",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ] else if (_isRecording) ...[
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.12),
                side: const BorderSide(color: Color(0xFFFF2A54)),
                padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 12.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.r),
                ),
              ),
              onPressed: _stopRecording,
              child: Text(
                "Finish Recording",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ] else ...[
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                "Cancel",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 14.sp,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
