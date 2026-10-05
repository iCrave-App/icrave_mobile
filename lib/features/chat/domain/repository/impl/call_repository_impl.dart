import 'dart:developer';
import 'package:icrave_mobile/features/chat/data/call.dart';
import 'package:icrave_mobile/features/chat/domain/repository/call_repository.dart';
import 'package:icrave_mobile/utils/services/sound_service.dart';

class CallRepositoryImpl extends CallRepository {
  CallSession? _currentSession;

  @override
  Future<void> initialize() async {
    log('CallRepositoryImpl initialized', name: 'CallRepository');
  }

  @override
  Future<void> startCall(CallSession callSession) async {
    _currentSession = callSession;
    log('Call started with ${callSession.callerName}', name: 'CallRepository');
    SoundService.instance.playCallRingtone(loop: true);
  }

  @override
  Future<void> acceptCall(CallSession callSession) async {
    _currentSession = callSession;
    log('Call accepted: ${callSession.callerName}', name: 'CallRepository');
    SoundService.instance.stopCallRingtone();
  }

  @override
  Future<void> endCall() async {
    log('Call ended', name: 'CallRepository');
    _currentSession = null;
    SoundService.instance.stopCallRingtone();
  }
}