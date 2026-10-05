import 'dart:developer';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Centralized sound effect manager for Crave:
/// - Calls (incoming/outgoing ringtone)
/// - Broadcast (start/join live stage)
/// - Raise Hands (listener requests mic in broadcast)
/// - Messages (incoming chat notification)
/// - Rooms (social audio lounge entrance)
class SoundService extends GetxService {
  static SoundService get instance {
    if (Get.isRegistered<SoundService>()) {
      return Get.find<SoundService>();
    }
    return Get.put(SoundService(), permanent: true);
  }

  late final AudioPlayer _ringtonePlayer;
  late final AudioPlayer _effectsPlayer;

  bool _isRinging = false;
  DateTime? _lastMessageSoundTime;

  static const String callRingtoneAsset = 'sounds/call_ringtone.wav';
  static const String broadcastLiveAsset = 'sounds/broadcast_live.wav';
  static const String raiseHandAsset = 'sounds/raise_hand.wav';
  static const String messageToneAsset = 'sounds/message_tone.wav';
  static const String roomJoinAsset = 'sounds/room_join.wav';

  @override
  void onInit() {
    super.onInit();
    _initPlayers();
  }

  void _initPlayers() {
    _ringtonePlayer = AudioPlayer();
    _effectsPlayer = AudioPlayer();

    // Configure playback mode
    try {
      _ringtonePlayer.setReleaseMode(ReleaseMode.loop);
      _effectsPlayer.setReleaseMode(ReleaseMode.stop);

      _ringtonePlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: true,
            contentType: AndroidContentType.music,
            usageType: AndroidUsageType.media,
            audioFocus: AndroidAudioFocus.gainTransient,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.playback,
            options: {
              AVAudioSessionOptions.defaultToSpeaker,
            },
          ),
        ),
      );

      _effectsPlayer.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            isSpeakerphoneOn: true,
            stayAwake: false,
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.notification,
            audioFocus: AndroidAudioFocus.gainTransientMayDuck,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: {
              AVAudioSessionOptions.mixWithOthers,
            },
          ),
        ),
      );
    } catch (e) {
      log('Error configuring SoundService audio context: $e', name: 'SoundService');
    }
  }

  /// 1. Calls: Play incoming or outgoing call ringtone (loops until stopped)
  Future<void> playCallRingtone({bool loop = true}) async {
    try {
      if (_isRinging) return;
      _isRinging = true;
      await _ringtonePlayer.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
      await _ringtonePlayer.stop();
      await _ringtonePlayer.play(AssetSource(callRingtoneAsset), volume: 0.85);
    } catch (e) {
      log('Error playing call ringtone: $e', name: 'SoundService');
    }
  }

  /// 1. Calls: Stop call ringtone immediately
  Future<void> stopCallRingtone() async {
    try {
      _isRinging = false;
      await _ringtonePlayer.stop();
    } catch (e) {
      log('Error stopping call ringtone: $e', name: 'SoundService');
    }
  }

  /// 2. Broadcast: Play modern ascending on-air jingle when going live or joining stage
  Future<void> playBroadcastSound() async {
    try {
      await _effectsPlayer.stop();
      await _effectsPlayer.play(AssetSource(broadcastLiveAsset), volume: 0.8);
    } catch (e) {
      log('Error playing broadcast sound: $e', name: 'SoundService');
    }
  }

  /// Alias for playBroadcastSound
  Future<void> playBroadcastLiveSound() => playBroadcastSound();

  /// 3. Raise Hands: Play clear gentle bell alert when someone raises hand in live broadcast
  Future<void> playRaiseHandSound() async {
    try {
      await _effectsPlayer.stop();
      await _effectsPlayer.play(AssetSource(raiseHandAsset), volume: 0.9);
    } catch (e) {
      log('Error playing raise hand sound: $e', name: 'SoundService');
    }
  }

  /// 4. Message: Play clean soft message notification chime (throttled to 400ms)
  Future<void> playMessageSound() async {
    try {
      final now = DateTime.now();
      if (_lastMessageSoundTime != null &&
          now.difference(_lastMessageSoundTime!).inMilliseconds < 400) {
        return; // Throttled to prevent overlapping on rapid incoming batches
      }
      _lastMessageSoundTime = now;
      await _effectsPlayer.stop();
      await _effectsPlayer.play(AssetSource(messageToneAsset), volume: 0.7);
    } catch (e) {
      log('Error playing message sound: $e', name: 'SoundService');
    }
  }

  /// 5. Rooms: Play warm ambient chord chime when joining / entering a social room
  Future<void> playRoomJoinSound() async {
    try {
      await _effectsPlayer.stop();
      await _effectsPlayer.play(AssetSource(roomJoinAsset), volume: 0.75);
    } catch (e) {
      log('Error playing room join sound: $e', name: 'SoundService');
    }
  }

  @override
  void onClose() {
    _ringtonePlayer.dispose();
    _effectsPlayer.dispose();
    super.onClose();
  }
}
